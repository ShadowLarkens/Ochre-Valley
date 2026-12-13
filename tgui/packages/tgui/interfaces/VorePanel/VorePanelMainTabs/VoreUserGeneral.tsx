import { useBackend } from 'tgui/backend';
import { Button, Section, Stack } from 'tgui-core/components';
import type { BellyData, GeneralPrefData } from '../types';
import { VoreUserPreferencesAesthetic } from '../VoreUserGeneralTabs/VoreUserPreferencesAesthetic';
import { VoreUserPreferencesSpont } from '../VoreUserGeneralTabs/VoreUserPreferencesSpont';
/**
 * Subtemplate of VoreBellySelectionAndCustomization
 */
export const VoreUserGeneral = (props: {
  general_pref_data?: GeneralPrefData;
  our_bellies: BellyData[];
  presets: string;
}) => {
  const { act } = useBackend();
  const { general_pref_data, our_bellies, presets } = props;

  return (
    <Section>
      <Stack vertical fill>
        {!!general_pref_data && (
          <>
            <Stack.Item>
              <VoreUserPreferencesSpont
                active_belly={general_pref_data.active_belly}
                our_bellies={our_bellies}
                spont_rear={general_pref_data.spont_rear}
                spont_front={general_pref_data.spont_front}
                spont_left={general_pref_data.spont_left}
                spont_right={general_pref_data.spont_right}
              />
            </Stack.Item>
            <Stack.Item grow>
              <VoreUserPreferencesAesthetic
                active_belly={general_pref_data.active_belly}
                belly_rub_target={general_pref_data.belly_rub_target}
                aestethicMessages={general_pref_data.aestethic_messages}
                our_bellies={our_bellies}
                vore_sprite_color={general_pref_data.vore_sprite_color}
                vore_sprite_multiply={general_pref_data.vore_sprite_multiply}
                vore_icon_options={general_pref_data.vore_icon_options}
                presets={presets}
              />
            </Stack.Item>
          </>
        )}
        <Stack.Divider />
        <Stack.Item>
          <Section>
            <Stack>
              <Stack.Item basis="49%">
                <Button fluid icon="save" onClick={() => act('saveprefs')}>
                  Save Prefs
                </Button>
              </Stack.Item>
              <Stack.Item basis="49%" grow>
                <Button fluid icon="undo" onClick={() => act('reloadprefs')}>
                  Reload Prefs
                </Button>
              </Stack.Item>
            </Stack>
          </Section>
        </Stack.Item>
      </Stack>
    </Section>
  );
};
