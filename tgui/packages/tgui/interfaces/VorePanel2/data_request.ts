import { useEffect } from 'react';
import { useBackendStrict } from 'tgui/backend';
import { sendAct } from 'tgui/events/act';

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

const updateRequestedPrefs = () => {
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
  requested: any;
};

export const useDataRequest = (required: RequestId[]) => {
  const { data } = useBackendStrict<Data>();

  // Stable as long as the contents and order of required are unchanged.
  const requiredKey = required.join('');
  // const uniqueRequired = useMemo(() => [...new Set(required)], [requiredKey]);

  useEffect(() => {
    for (const path of required) {
      CURRENT_REQUESTS[path] = (CURRENT_REQUESTS[path] ?? 0) + 1;
    }

    updateRequestedPrefs();

    return () => {
      for (const path of required) {
        const count = CURRENT_REQUESTS[path];

        if (count === undefined || count <= 1) {
          delete CURRENT_REQUESTS[path];
        } else {
          CURRENT_REQUESTS[path] = count - 1;
        }
      }

      updateRequestedPrefs();
    };
  }, [requiredKey]);

  return data.requested;
};
