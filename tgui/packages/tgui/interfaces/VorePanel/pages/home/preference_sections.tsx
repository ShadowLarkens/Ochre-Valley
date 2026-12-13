import { useBackend, useBackendStrict } from 'tgui/backend';
import {
  Box,
  Button,
  NoticeBox,
  NumberInput,
  Stack,
} from 'tgui-core/components';
import { VorePanelEditTextTabs } from '../../components/editors/VorePaneldEditTextTabs';
import { aestheticTabsToIcons } from '../../constants';
import { fixCorruptedData } from '../../functions';
import type { Data, PrefData } from '../../types';
import { Category, PrefType } from './constants';
import { type PrefEntry, PrefGeneric } from './preference_types';
import { PreferenceToggles } from './toggles';

export type VorePreferencesSection = {
  heading: string;
  id: string;
  content?: PrefEntry[];
  component?: React.FC<{ prefs: PrefData }>;
  children?: VorePreferencesSection[];
};

const VoreSpawn = (props: { prefs: PrefData }) => {
  const { act } = useBackend();
  const { prefs } = props;
  return (
    <Stack vertical>
      <Stack.Item>
        <Stack>
          <Stack.Item>
            <PrefGeneric
              entry={{
                type: PrefType.Toggle,
                action: 'toggle_latejoin_vore',
                key: 'latejoin_vore',
                content: {
                  enabled: 'Vore Spawn Pred Enabled',
                  disabled: 'Vore Spawn Pred Disabled',
                },
                tooltip: {
                  main: 'Toggle late join vore spawnpoint.',
                  enable: 'Click here to turn on vorish spawnpoint.',
                  disable: 'Click here to turn off vorish spawnpoint.',
                },
              }}
              prefs={prefs}
            />
          </Stack.Item>
          <Stack.Item>
            <PrefGeneric
              entry={{
                type: PrefType.Toggle,
                action: 'toggle_no_latejoin_vore_warning',
                key: 'no_spawnpred_warning',
                content: {
                  enabled: 'Auto Accept Enabled',
                  disabled: 'Auto Accept Disabled',
                },
                tooltip: {
                  main:
                    'This button is to disable the vore spawnpoint confirmations ' +
                    (prefs.no_spawnpred_warning_save
                      ? '(round persistent).'
                      : '(no round persistence).'),
                  enable:
                    'Click here to auto accept spawnpoint confirmations after ' +
                    String(prefs.no_spawnpred_warning_time) +
                    ' seconds.',
                  disable:
                    'Click here to no longer auto accept spawnpoint confirmations after ' +
                    String(prefs.no_spawnpred_warning_time) +
                    ' seconds.',
                },
                backgroundColor: {
                  enabled: prefs.no_spawnpred_warning_save
                    ? 'green'
                    : '#8B8000',
                  disabled: '',
                },
              }}
              prefs={prefs}
            />
          </Stack.Item>
          <Stack.Item>
            <Button
              fluid
              backgroundColor={prefs.no_spawnpred_warning_save ? 'green' : ''}
              tooltip="Toggles vore spawnpoint auto accept persistency."
              tooltipPosition="top"
              onClick={() => act('toggle_no_latejoin_vore_warning_persists')}
            >
              P
            </Button>
          </Stack.Item>
          <Stack.Item>
            <NumberInput
              fluid
              value={prefs.no_spawnpred_warning_time}
              minValue={0}
              maxValue={30}
              unit="s"
              step={5}
              stepPixelSize={20}
              onChange={(value) =>
                act('adjust_no_latejoin_vore_warning_time', {
                  new_pred_time: value,
                })
              }
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Stack>
          <Stack.Item>
            <PrefGeneric
              entry={{
                type: PrefType.Toggle,
                action: 'toggle_latejoin_prey',
                key: 'latejoin_prey',
                content: {
                  enabled: 'Vore Spawn Prey Enabled',
                  disabled: 'Vore Spawn Prey Disabled',
                },
                tooltip: {
                  main: 'Toggle late join preds spawning on you.',
                  enable: 'Click here to turn on preds spawning around you.',
                  disable: 'Click here to turn off preds spawning around you.',
                },
              }}
              prefs={prefs}
            />
          </Stack.Item>
          <Stack.Item>
            <PrefGeneric
              entry={{
                type: PrefType.Toggle,
                action: 'toggle_no_latejoin_prey_warning',
                key: 'no_spawnprey_warning',
                content: {
                  enabled: 'Auto Accept Enabled',
                  disabled: 'Auto Accept Disabled',
                },
                tooltip: {
                  main:
                    'This button is to disable the pred spawning on you confirmations ' +
                    (prefs.no_spawnprey_warning_save
                      ? '(round persistent).'
                      : '(no round persistence).'),
                  enable:
                    'Click here to auto accept pred spawning on you confirmations after ' +
                    String(prefs.no_spawnprey_warning_time) +
                    ' seconds.',
                  disable:
                    'Click here to no longer auto accept pred spawning on you confirmations after ' +
                    String(prefs.no_spawnprey_warning_time) +
                    ' seconds.',
                },
                backgroundColor: {
                  enabled: prefs.no_spawnprey_warning_save
                    ? 'green'
                    : '#8B8000',
                  disabled: '',
                },
              }}
              prefs={prefs}
            />
          </Stack.Item>
          <Stack.Item>
            <Button
              fluid
              backgroundColor={prefs.no_spawnprey_warning_save ? 'green' : ''}
              tooltip="Toggles preyspawn auto accept persistency."
              tooltipPosition="top"
              onClick={() => act('toggle_no_latejoin_prey_warning_persists')}
            >
              P
            </Button>
          </Stack.Item>
          <Stack.Item>
            <NumberInput
              fluid
              value={prefs.no_spawnprey_warning_time}
              minValue={0}
              maxValue={30}
              unit="s"
              step={5}
              stepPixelSize={20}
              onChange={(value) =>
                act('adjust_no_latejoin_prey_warning_time', {
                  new_prey_time: value,
                })
              }
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
    </Stack>
  );
};

const VoreUserPreferencesAesthetic = () => {
  const { data } = useBackendStrict<Data>();
  const { general_pref_data } = data;

  if (!general_pref_data) {
    return null;
  }

  const { aestethic_messages } = general_pref_data;

  const sanitizeCorruption = fixCorruptedData(
    aestethic_messages.active_message,
  );

  return (
    <Box height={20}>
      {!!sanitizeCorruption.corrupted && (
        <NoticeBox danger>
          Your {`>${aestethic_messages.aest_subtab}<`} messages are corrupted,
          please edit and save them!
        </NoticeBox>
      )}
      <VorePanelEditTextTabs
        exactLength
        editMode={true}
        messsageOptionsLeft={aestethic_messages.possible_messages}
        activeTab={aestethic_messages.aest_subtab}
        tabAction="change_aset_message_option"
        tabsToIcons={aestheticTabsToIcons}
        tooltip={aestethic_messages.tooltip}
        maxLength={aestethic_messages.max_length}
        activeMessage={sanitizeCorruption.data}
        action={aestethic_messages.set_action}
        listAction="b_msgs"
        disableLegacyInput={!Array.isArray(sanitizeCorruption.data)}
        subAction={aestethic_messages.sub_action}
        button_action={aestethic_messages.button_action}
        button_label={aestethic_messages.button_label}
        button_data={!!aestethic_messages.button_data}
        button_tooltip={aestethic_messages.button_tooltip}
      />
    </Box>
  );
};

export const VorePreferences: VorePreferencesSection[] = [
  {
    heading: 'Preferences',
    id: 'prefsouter',
    children: [
      {
        heading: 'Prey & Pred',
        id: 'vorepreypredsettings',
        content: Object.entries(PreferenceToggles)
          .filter(([_key, value]) => value.category === Category.Both)
          .map(([key, value]) => ({
            type: PrefType.Toggle,
            key,
            action: value.action,
            tooltip: value.tooltip,
            content: value.content,
          })),
      },
      {
        heading: 'Pred-only',
        id: 'vorepredonlysettings',
        content: Object.entries(PreferenceToggles)
          .filter(([_key, value]) => value.category === Category.Pred)
          .map(([key, value]) => ({
            type: PrefType.Toggle,
            key,
            action: value.action,
            tooltip: value.tooltip,
            content: value.content,
          })),
      },
      {
        heading: 'Prey-only',
        id: 'vorepreyonlysettings',
        content: [
          ...Object.entries(PreferenceToggles)
            .filter(([_key, value]) => value.category === Category.Prey)
            .map(([key, value]) => ({
              type: PrefType.Toggle as const,
              key,
              action: value.action,
              tooltip: value.tooltip,
              content: value.content,
            })),
          {
            type: PrefType.Dropdown,
            prefix: 'Size Stripping',
            key: 'strip_active',
            action: 'switch_strip_mode_pref',
            tooltip:
              'Allows you to set if you should get stripped while being resized and how much should get stripped.',
            options: {
              '0': { displayText: 'Drop Nothing' },
              '1': {
                displayText: 'Drop Equipment',
                color: 'green',
                enabled: true,
              },
              '2': {
                displayText: 'Drop Equipment and Underwear',
                color: 'green',
                enabled: true,
              },
            },
          },
          {
            type: PrefType.Dropdown,
            prefix: 'Selective Mode Preference',
            key: 'selective_active',
            action: 'switch_selective_mode_pref',
            tooltip:
              'Allows to set the personal belly mode preference for selective bellies.',
            options: {
              Default: { displayText: 'Default' },
              Digest: { displayText: 'Digest', color: 'red', enabled: true },
              Absorb: { displayText: 'Absorb', color: 'purple', enabled: true },
              Drain: { displayText: 'Drain', color: 'orange', enabled: true },
            },
          },
          {
            type: PrefType.Number,
            action: 'set_max_voreoverlay_alpha',
            key: 'max_voreoverlay_alpha',
            min: 0,
            max: 255,
            tooltip:
              'Sets the maximum opacity of vore overlays, so that you can always have them be transparent if you want.',
            prefix: 'Max Overlay Alpha',
          },
        ],
      },
      {
        heading: 'Vore Spawn',
        id: 'vorespawnsettings',
        component: VoreSpawn,
      },
      {
        heading: 'Other',
        id: 'voreothersettings',
        content: Object.entries(PreferenceToggles)
          .filter(([_key, value]) => value.category === Category.Other)
          .map(([key, value]) => ({
            type: PrefType.Toggle,
            key,
            action: value.action,
            tooltip: value.tooltip,
            content: value.content,
          })),
      },
      {
        heading: 'Aesthetics',
        id: 'aesthetics',
        component: VoreUserPreferencesAesthetic,
      },
    ],
  },
];

const flatten = (
  sections: VorePreferencesSection[],
  level: number = 0,
): (VorePreferencesSection & { level: number })[] => {
  return sections.flatMap(({ id, heading, content, children = [] }) => [
    { id, heading, content, level },
    ...flatten(children, level + 1),
  ]);
};

export const VorePreferencesFlat = flatten(VorePreferences);
