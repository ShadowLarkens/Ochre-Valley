import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Button, NoticeBox, Stack, Tabs } from 'tgui-core/components';
import { VoreContentsPreyPanel } from './components/BellyUI/tabs/ContentTab/VoreContentsPreyPanel';
import { VoreHomepage } from './pages/VoreHomepage';
import { VoreInsidePanel } from './pages/VoreInsidePanel';
import { VoreMobBellies } from './pages/VoreMobBellies';
import { VorePresetPanel } from './pages/VorePresetPanel';
import { type Data, VoreActiveTab } from './types';

/**
 * There are three main sections to this UI.
 *  - The Inside Panel, where all relevant data for interacting with a belly you're in is located.
 *  - The Belly Selection Panel, where you can select what belly people will go into and customize the active one.
 *  - User Preferences, where you can adjust all of your vore preferences on the fly.
 */

export const VorePanel = () => {
  const { act, data } = useBackend<Data>();

  const {
    active_tab,
    persist_edit_mode,
    can_manage_bellies,
    is_vore_charmob,
    inside,
    our_bellies,
    prey_abilities,
    intent_data,
    host_mobtype,
    unsaved_changes,
  } = data;

  const [editMode, setEditMode] = useState(!!persist_edit_mode);
  const tabs: (React.JSX.Element | null | undefined)[] = [];

  tabs[VoreActiveTab.Home] = <VoreHomepage />;
  tabs[VoreActiveTab.MobBellies] =
    our_bellies && host_mobtype && can_manage_bellies ? (
      <VoreMobBellies toggleEditMode={setEditMode} editMode={editMode} />
    ) : null;
  tabs[VoreActiveTab.Prey] = (
    <>
      <VoreInsidePanel inside={inside} />
      <VoreContentsPreyPanel
        inside={inside}
        prey_abilities={prey_abilities}
        intent_data={intent_data}
      />
    </>
  );
  tabs[VoreActiveTab.Presets] = <VorePresetPanel />;

  return (
    <Window width={1200} height={760}>
      <Window.Content fitted>
        <Stack fill vertical>
          {(unsaved_changes && is_vore_charmob && (
            <Stack.Item>
              <NoticeBox danger>
                <Stack>
                  <Stack.Item basis="90%">
                    Warning: Unsaved Preference Changes!
                  </Stack.Item>
                  <Stack.Item>
                    <Button icon="save" onClick={() => act('saveprefs')}>
                      Save Prefs
                    </Button>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="download"
                      onClick={() => {
                        act('saveprefs');
                        act('exportpanel');
                      }}
                    >
                      Save Prefs & Export
                    </Button>
                  </Stack.Item>
                </Stack>
              </NoticeBox>
            </Stack.Item>
          )) ||
            ''}
          <Stack.Item>
            <Tabs>
              <Tabs.Tab
                selected={active_tab === VoreActiveTab.Home}
                onClick={() => act('change_tab', { tab: VoreActiveTab.Home })}
                icon="house"
                pr={1}
              >
                Home
              </Tabs.Tab>
              {can_manage_bellies ? (
                <Tabs.Tab
                  selected={active_tab === VoreActiveTab.MobBellies}
                  onClick={() =>
                    act('change_tab', { tab: VoreActiveTab.MobBellies })
                  }
                  icon="circle-user"
                  pr={1}
                >
                  Mob Bellies
                </Tabs.Tab>
              ) : null}
              <Tabs.Tab
                selected={active_tab === VoreActiveTab.Presets}
                onClick={() =>
                  act('change_tab', { tab: VoreActiveTab.Presets })
                }
                icon="list"
                pr={1}
              >
                Presets
              </Tabs.Tab>
              <Tabs.Tab
                selected={active_tab === VoreActiveTab.Prey}
                onClick={() => act('change_tab', { tab: VoreActiveTab.Prey })}
                icon="carrot"
                pr={1}
              >
                Prey
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>
          <Stack.Item grow ml={1} mr={1}>
            {tabs[active_tab] || 'Error'}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
