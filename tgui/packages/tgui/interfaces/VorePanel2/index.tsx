import { useSharedState } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Button, Stack, Tabs } from 'tgui-core/components';
import { ActiveBellies } from './tabs/active_bellies';
import { BellyPresets } from './tabs/belly_presets';
import { Home } from './tabs/home';
import { Inside } from './tabs/inside';

enum Tab {
  Home = 'Home',
  ActiveBellies = 'Active Bellies',
  BellyPresets = 'Belly Presets',
  Inside = 'Inside',
}

const tabs = [Tab.Home, Tab.ActiveBellies, Tab.BellyPresets, Tab.Inside];

export const VorePanel2 = () => {
  const [mainTab, setMainTab] = useSharedState('tab', Tab.Home);

  return (
    <Window width={1280} height={720}>
      <Window.Content fitted>
        <Stack fill align="stretch" vertical>
          <Stack.Item>
            <Stack align="flex-end">
              <Stack.Item grow>
                <Tabs>
                  {tabs.map((tab) => (
                    <Tabs.Tab
                      key={tab}
                      selected={mainTab === tab}
                      onClick={() => setMainTab(tab)}
                    >
                      {tab}
                    </Tabs.Tab>
                  ))}
                </Tabs>
              </Stack.Item>
              <Stack.Item mr={2}>
                <Button fluid>Save</Button>
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <MainTabContent tab={mainTab} />
        </Stack>
      </Window.Content>
    </Window>
  );
};

const MainTabContent = (props: { tab: Tab }) => {
  const { tab } = props;

  let inner;
  switch (tab) {
    case Tab.Home:
      return <Home />;
    case Tab.ActiveBellies:
      return <ActiveBellies />;
    case Tab.BellyPresets:
      return <BellyPresets />;
    case Tab.Inside:
      return <Inside />;
  }
};
