import { useState } from 'react';
import { useBackendStrict } from 'tgui/backend';
import {
  Button,
  Divider,
  Icon,
  Input,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { createSearch } from 'tgui-core/string';
import { VoreAutotransferFlowchart } from '../components/BellyUI/tabs/AutotransferFlowchart/VoreAutotransferFlowchart';
import { VoreBellyUI } from '../components/BellyUI/VoreBellyUI';
import { VorePanelEditToggle } from '../components/VorePanelCommonElements';
import { digestModeToColor } from '../constants';
import type { BellyData, Data } from '../types';

export const VoreMobBellies = (props: {
  toggleEditMode: React.Dispatch<React.SetStateAction<boolean>>;
  editMode: boolean;
}) => {
  const { act, data } = useBackendStrict<Data>();

  const { toggleEditMode, editMode } = props;

  const {
    our_bellies,
    selected,
    persist_edit_mode,
    min_belly_name,
    max_belly_name,
  } = data;

  const [showSearch, setShowSearch] = useState(false);
  const [createNewBelly, setCreateNewBelly] = useState(false);
  const [autotransfer, setAutotransfer] = useState(false);
  const [currentNewName, setCurrentNewName] = useState('');
  const [searchedBellies, setSearchedBellies] = useState('');

  const bellySearch = createSearch(
    searchedBellies,
    (belly: BellyData) => belly.name,
  );

  const belliesToDisplay = our_bellies!.filter(bellySearch);
  const bellyDropdownNames = our_bellies!.map((belly) => {
    return { displayText: belly.name, value: belly.ref };
  });

  function applyNewBelly(newName: string) {
    act('newbelly', { val: newName });
    clearBellyNameInput();
  }

  function clearBellyNameInput() {
    setCreateNewBelly(false);
    setCurrentNewName('');
  }

  return (
    <Stack fill>
      <Stack.Item shrink basis="20%">
        <Section
          title="My Bellies"
          scrollable
          fill
          buttons={
            <Button
              icon="magnifying-glass"
              selected={showSearch}
              onClick={() => setShowSearch(!showSearch)}
            />
          }
        >
          <Tabs vertical>
            <Tabs.Tab onClick={() => setCreateNewBelly(true)}>
              {createNewBelly ? (
                <Input
                  fluid
                  autoFocus
                  value={currentNewName}
                  color={
                    currentNewName.length < min_belly_name ? 'red' : undefined
                  }
                  maxLength={max_belly_name}
                  onEnter={(value) => {
                    applyNewBelly(value);
                  }}
                  onChange={(value) => setCurrentNewName(value)}
                  onEscape={() => clearBellyNameInput()}
                  onBlur={() => clearBellyNameInput()}
                />
              ) : (
                <>
                  New
                  <Icon name="plus" ml={0.5} />
                </>
              )}
            </Tabs.Tab>
            <Tabs.Tab onClick={() => act('exportpanel')}>
              Export
              <Icon name="file-export" ml={0.5} />
            </Tabs.Tab>
            <Tabs.Tab onClick={() => act('importpanel')}>
              Import
              <Icon name="file-import" ml={0.5} />
            </Tabs.Tab>
            <Tabs.Tab
              selected={autotransfer}
              onClick={() => setAutotransfer(true)}
            >
              Autotransfer
              <Icon name="transfer" ml={0.5} />
            </Tabs.Tab>
            <Divider />
            {showSearch && (
              <>
                <Input
                  fluid
                  placeholder="Search for bellies..."
                  onChange={(value) => setSearchedBellies(value)}
                />
                <Divider />
              </>
            )}
            {belliesToDisplay.map((belly) => (
              <Stack.Item key={belly.name} mb={0.5}>
                <Stack
                  align="center"
                  textColor={
                    (belly.selected && digestModeToColor[belly.digest_mode!]) ||
                    null
                  }
                >
                  <Stack.Item basis="10%">
                    <Button.Checkbox
                      checked={!!belly.active}
                      tooltip="Makes this belly active for voring someone."
                      onClick={() =>
                        act('bellypick_active', { bellypick: belly.ref })
                      }
                    />
                  </Stack.Item>
                  <Stack.Item grow minWidth={0}>
                    <Tabs.Tab
                      selected={!!belly.selected && !autotransfer}
                      textColor={digestModeToColor[belly.digest_mode!]}
                      onClick={() => {
                        setAutotransfer(false);
                        act('bellypick', { bellypick: belly.ref });
                      }}
                      style={{
                        whiteSpace: 'wrap',
                      }}
                    >
                      {belly.name} ({belly.contents})
                    </Tabs.Tab>
                  </Stack.Item>
                </Stack>
              </Stack.Item>
            ))}
          </Tabs>
        </Section>
      </Stack.Item>
      <Stack.Item grow>
        {autotransfer ? (
          <VoreAutotransferFlowchart />
        ) : selected ? (
          <Section
            fill
            fitted
            title={selected.belly_name}
            buttons={
              <VorePanelEditToggle
                editMode={editMode}
                persistEditMode={persist_edit_mode}
                toggleEditMode={toggleEditMode}
              />
            }
          >
            <VoreBellyUI
              bellyDropdownNames={bellyDropdownNames}
              belly={selected}
              editMode={editMode}
            />
          </Section>
        ) : null}
      </Stack.Item>
    </Stack>
  );
};
