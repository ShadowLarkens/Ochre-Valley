//! Prefs are sent to us in a Record<string, string | number>, it is up to us
//! to define what editor we use for each key.

import { useBackend } from 'tgui/backend';
import { Box, Button, Stack } from 'tgui-core/components';
import { VorePanelEditDropdown } from '../../components/editors/VorePanelEditDropdown';
import { VorePanelEditNumber } from '../../components/editors/VorePanelEditNumber';
import type { DropdownEntry, PrefData } from '../../types';
import { PrefType } from './constants';

export type PrefEntryToggle = {
  type: PrefType.Toggle;
  key: string;
  action: string;
  tooltip: { main: string; enable: string; disable: string };
  content: { enabled: string; disabled: string };
  backgroundColor?: {
    enabled: string;
    disabled: string;
  };
};

export type PrefEntryNumber = {
  type: PrefType.Number;
  action: string;
  key: string;
  tooltip: string;
  prefix: string;
  min: number;
  max: number;
};

export type PrefEntryDropdown = {
  type: PrefType.Dropdown;
  action: string;
  key: string;
  tooltip: string;
  prefix: string;
  options: Record<
    string,
    { displayText: string; color?: string; enabled?: boolean }
  >;
};

export type PrefEntry = PrefEntryToggle | PrefEntryNumber | PrefEntryDropdown;

export const PrefGeneric = (props: { entry: PrefEntry; prefs: PrefData }) => {
  const { entry, prefs } = props;
  switch (entry.type) {
    case PrefType.Toggle:
      return <PrefToggle entry={entry} pref={prefs[entry.key]} />;
    case PrefType.Number:
      return <PrefNumber entry={entry} pref={prefs[entry.key]} />;
    case PrefType.Dropdown:
      return <PrefDropdown entry={entry} pref={prefs[entry.key]} />;
    default:
      return <PrefUnknown entry={entry} />;
  }
};

const PrefToggle = (props: {
  entry: PrefEntryToggle;
  pref: string | number | null;
}) => {
  const { act } = useBackend();
  const { entry, pref } = props;
  const enabled = !!pref;

  return (
    <Box>
      <Button.Checkbox
        checked={enabled}
        backgroundColor={
          enabled
            ? entry.backgroundColor?.enabled
            : entry.backgroundColor?.disabled
        }
        fluid
        onClick={() => act(entry.action)}
        tooltip={
          entry.tooltip.main || enabled
            ? entry.tooltip.disable
            : entry.tooltip.enable
        }
      >
        {enabled ? entry.content.enabled : entry.content.disabled}
      </Button.Checkbox>
    </Box>
  );
};

const PrefNumber = (props: {
  entry: PrefEntryNumber;
  pref: string | number | null;
}) => {
  const { entry } = props;
  if (!props.pref) {
    return null;
  }
  const pref = Number.parseInt(`${props.pref}`, 10);

  return (
    <Stack align="center" justify="center">
      <Stack.Item>{entry.prefix}</Stack.Item>
      <Stack.Item>
        <VorePanelEditNumber
          editMode
          action={entry.action}
          value={pref}
          minValue={entry.min}
          maxValue={entry.max}
          tooltip={entry.tooltip}
        />
      </Stack.Item>
    </Stack>
  );
};

const PrefDropdown = (props: {
  entry: PrefEntryDropdown;
  pref: string | number | null;
}) => {
  const { entry } = props;

  let { pref } = props;
  if (!pref) {
    pref = Object.keys(entry.options)[0];
  }
  pref = pref.toString();

  const options: DropdownEntry[] = Object.entries(entry.options).map(
    ([key, entry]) => ({
      displayText: entry.displayText,
      value: key,
    }),
  );

  return (
    <VorePanelEditDropdown
      editMode={true}
      icon={entry.options[pref].enabled ? 'toggle-on' : 'toggle-off'}
      action={entry.action}
      options={options}
      color={entry.options[pref].color}
      entry={`${entry.prefix}: ${entry.options[pref].displayText}`}
      tooltip={entry.tooltip}
      tooltipPosition="top"
    />
  );
};

const PrefUnknown = (props: { entry: PrefEntry }) => {
  return <Box>Unknown: {JSON.stringify(props)}</Box>;
};
