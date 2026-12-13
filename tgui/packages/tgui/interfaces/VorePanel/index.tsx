import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Button, NoticeBox, Stack, Tabs } from 'tgui-core/components';
import { VoreHomepage } from './pages/home';
import type { Data } from './types';
import { VoreBellySelectionAndCustomization } from './VorePanelMainTabs/VoreBellySelectionAndCustomization';
import { VoreInsidePanel } from './VorePanelMainTabs/VoreInsidePanel';
import { VoreContentsPreyPanel } from './VoreSelectedBellyTabs/VoreContentsPreyPanel';

/**
 * There are three main sections to this UI.
 *  - The Inside Panel, where all relevant data for interacting with a belly you're in is located.
 *  - The Belly Selection Panel, where you can select what belly people will go into and customize the active one.
 *  - User Preferences, where you can adjust all of your vore preferences on the fly.
 */

enum Tab {
  Home = 0,
  ActiveBellies = 1,
  Prey = 2,
}

export const VorePanel = () => {
  const { act, data } = useBackend<Data>();

  const {
    active_tab,
    active_vore_tab,
    persist_edit_mode,
    inside,
    our_bellies,
    selected,
    show_pictures,
    icon_overflow,
    prey_abilities,
    intent_data,
    host_mobtype,
    unsaved_changes,
    vore_words,
    min_belly_name,
    max_belly_name,
    presets,
  } = data;

  const [editMode, setEditMode] = useState(!!persist_edit_mode);
  const tabs: (React.JSX.Element | null | undefined)[] = [];

  tabs[Tab.Home] = <VoreHomepage />;
  tabs[Tab.ActiveBellies] = our_bellies && selected && host_mobtype && (
    <VoreBellySelectionAndCustomization
      activeVoreTab={active_vore_tab}
      our_bellies={our_bellies}
      selected={selected}
      show_pictures={show_pictures}
      host_mobtype={host_mobtype}
      icon_overflow={icon_overflow}
      vore_words={vore_words}
      toggleEditMode={setEditMode}
      editMode={editMode}
      persist_edit_mode={persist_edit_mode}
      minBellyName={min_belly_name}
      maxBellyName={max_belly_name}
      presets={presets}
    />
  );
  tabs[Tab.Prey] = (
    <>
      <VoreInsidePanel inside={inside} />
      <VoreContentsPreyPanel
        inside={inside}
        prey_abilities={prey_abilities}
        intent_data={intent_data}
        show_pictures={show_pictures}
        icon_overflow={icon_overflow}
      />
    </>
  );

  return (
    <Window width={1030} height={760}>
      <Window.Content fitted>
        <Stack fill vertical>
          {(unsaved_changes && (
            <Stack.Item>
              <NoticeBox danger>
                <Stack>
                  <Stack.Item basis="90%">Warning: Unsaved Changes!</Stack.Item>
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
                      Save Prefs & Export Selected Belly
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
                selected={active_tab === Tab.Home}
                onClick={() => act('change_tab', { tab: Tab.Home })}
                icon="house"
                pr={1}
              >
                Home
              </Tabs.Tab>
              <Tabs.Tab
                selected={active_tab === Tab.ActiveBellies}
                onClick={() => act('change_tab', { tab: Tab.ActiveBellies })}
                icon="tooth"
                pr={1}
              >
                Active Bellies
              </Tabs.Tab>
              <Tabs.Tab
                selected={active_tab === Tab.Prey}
                onClick={() => act('change_tab', { tab: Tab.Prey })}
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
