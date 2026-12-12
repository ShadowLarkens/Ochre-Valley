import {
  type CombinedVorePanelResponse,
  VorePanelDataSchema,
  type VorePanelKey,
} from 'common/vore_panel_bindings';
import { useEffect, useMemo } from 'react';
import { useBackendStrict } from 'tgui/backend';
import { sendAct } from 'tgui/events/act';
import { logger } from 'tgui/logging';

export type RequestId = string;

// Constant session ID to detect other clients and if we lose the page context
const sessionId = crypto.randomUUID();

// Current requests for data, with number of requesters
const CURRENT_REQUESTS: Partial<Record<RequestId, number>> = {};

// Used to handle out-of-order stuff
let clientRevision = 0;
let lastRequestedPrefs = new Set<RequestId>();

// Turn our map into a set of actual IDs
const getRequestedPrefs = (): Set<RequestId> => {
  return new Set(Object.keys(CURRENT_REQUESTS) as RequestId[]);
};

// Used to check if our set actually changed
const sameSet = <T>(a: Set<T>, b: Set<T>): boolean => {
  return a.size === b.size && a.values().every((value) => b.has(value));
};

// Updating our requested prefs has a debounce in case of rapid switching
// or flickering, or rapid mounting
const DEBOUNCE_MS = 20;
let debounceTimer: ReturnType<typeof setTimeout> | undefined;

const updateRequestedData = () => {
  if (debounceTimer !== undefined) {
    clearTimeout(debounceTimer);
  }

  debounceTimer = setTimeout(() => {
    debounceTimer = undefined;

    const next = getRequestedPrefs();

    if (sameSet(lastRequestedPrefs, next)) {
      return;
    }

    lastRequestedPrefs = new Set(next);
    clientRevision += 1;

    sendAct('update_requested_data', {
      session_id: sessionId,
      client_revision: clientRevision,
      requested_data: [...next],
    });
  }, DEBOUNCE_MS);
};

// Internal data
type Data = {
  requested: Record<string, any>;
};

export type UseDataRequestReturn<K extends readonly VorePanelKey[]> = {
  result: CombinedVorePanelResponse<K> | null;
  errors: string[];
};

/**
 * Call this to get data out of the handle_data_request system.
 * @param required List of required data for this component
 * @returns `{ your data }` if all goes well, `null` if there was a parsing error,
 * or `undefined` if parts of your data are missing, which indicates the server has not yet loaded it.
 */
export const useDataRequest = <K extends readonly VorePanelKey[]>(
  required: K,
): UseDataRequestReturn<K> => {
  const { data } = useBackendStrict<Data>();

  // Stable as long as the contents and order of required are unchanged.
  const requiredKey = required.join('');

  useEffect(() => {
    for (const path of required) {
      CURRENT_REQUESTS[path] = (CURRENT_REQUESTS[path] ?? 0) + 1;
    }

    updateRequestedData();

    return () => {
      for (const path of required) {
        const count = CURRENT_REQUESTS[path];

        if (count === undefined || count <= 1) {
          delete CURRENT_REQUESTS[path];
        } else {
          CURRENT_REQUESTS[path] = count - 1;
        }
      }

      updateRequestedData();
    };
  }, [requiredKey]);

  // Actually parse The Thing
  const parsedData = useMemo(() => {
    const parsedData: object[] = [];
    const errors: string[] = [];

    for (let i = 0; i < required.length; i++) {
      const key = required[i];
      const field = key.substring(key.lastIndexOf('.') + 1);

      // The server hasn't supplied this data yet.
      if (!(field in data.requested)) {
        return { result: null, errors: [] };
      }

      const result = VorePanelDataSchema[required[i]].safeParse(data.requested);
      if (result.success) {
        parsedData.push(result.data);
        continue;
      }

      for (const issue of result.error.issues) {
        errors.push(`${issue.message} at ${issue.path}`);
        console.error(issue);
        logger.error(issue);
      }
      console.info(data.requested);
    }

    if (parsedData.length !== required.length) {
      console.error('Refusing to give any data due to zod validation error.');
      return { result: null, errors: errors };
    }

    return { result: Object.assign({}, ...parsedData), errors };
  }, [requiredKey, data.requested]);

  return parsedData as UseDataRequestReturn<K>;
};
