import { useState } from 'react';
import { useBackendStrict, useSharedState } from 'tgui/backend';
import {
  Box,
  Button,
  Divider,
  ImageButton,
  Input,
  LabeledList,
  NoticeBox,
  Section,
  Stack,
  Tabs,
  Tooltip,
} from 'tgui-core/components';
import { VoreAutotransferFlowchartContent } from '../components/BellyUI/tabs/AutotransferFlowchart/VoreAutotransferFlowchart';
import { VoreBellyUI } from '../components/BellyUI/VoreBellyUI';
import { VorePanelEditToggle } from '../components/VorePanelCommonElements';
import type { Data } from '../types';

enum Tab {
  Select,
  Edit,
  Autotransfer,
  Belly,
}

export const VorePresetPanel = () => {
  const { act, data } = useBackendStrict<Data>();
  const [tab, setTab] = useSharedState('vore-preset-tab', Tab.Select);

  const selectBelly = (ref: string) => {
    act('preset_pick_belly', { ref });
    setTab(Tab.Belly);
  };

  const { active_preset, active_preset_unsaved } = data;

  // Creating new bellies, copy-pasted from VoreBellySelectionAndCustomization
  const [createNewBelly, setCreateNewBelly] = useState(false);
  const [currentNewName, setCurrentNewName] = useState('');
  function applyNewBelly(name: string) {
    act('preset_add_belly', { name });
    clearBellyNameInput();
  }

  function clearBellyNameInput() {
    setCreateNewBelly(false);
    setCurrentNewName('');
  }

  return (
    <Stack fill vertical>
      {(active_preset_unsaved && (
        <Stack.Item>
          <NoticeBox danger>
            <Stack>
              <Stack.Item basis="90%">
                Warning: Active Preset Changes!
              </Stack.Item>
              <Stack.Item>
                <Button icon="save" onClick={() => act('preset_save')}>
                  Save Presets
                </Button>
              </Stack.Item>
            </Stack>
          </NoticeBox>
        </Stack.Item>
      )) ||
        ''}
      <Stack.Item grow>
        <Stack fill>
          <Stack.Item basis="15%">
            <Section fill scrollable>
              <Stack fill vertical>
                <Stack.Item grow>
                  <Tabs fill vertical>
                    <Tabs.Tab
                      selected={tab === Tab.Select}
                      onClick={() => setTab(Tab.Select)}
                    >
                      {active_preset?.name || '[Select Preset]'}
                    </Tabs.Tab>
                    <Tabs.Tab
                      selected={tab === Tab.Edit}
                      onClick={() => setTab(Tab.Edit)}
                    >
                      Edit Preset
                    </Tabs.Tab>
                    <Divider />
                    {active_preset ? (
                      <>
                        <Tabs.Tab
                          icon="file"
                          onClick={() => act('preset_add_belly_reference')}
                        >
                          <Tooltip
                            content="Add a reference to an existing belly preset.\
                          This will not copy the belly, but will instead reference it.\
                          Changes to the referenced belly will affect this preset as well."
                          >
                            Reference Belly
                          </Tooltip>
                        </Tabs.Tab>
                        <Tabs.Tab
                          icon="plus"
                          onClick={() => setCreateNewBelly(true)}
                        >
                          {createNewBelly ? (
                            <Input
                              fluid
                              autoFocus
                              value={currentNewName}
                              color={
                                currentNewName.length < data.min_belly_name
                                  ? 'red'
                                  : undefined
                              }
                              maxLength={data.max_belly_name}
                              onEnter={(value) => {
                                applyNewBelly(value);
                              }}
                              onChange={(value) => setCurrentNewName(value)}
                              onEscape={() => clearBellyNameInput()}
                              onBlur={() => clearBellyNameInput()}
                            />
                          ) : (
                            'New Belly'
                          )}
                        </Tabs.Tab>
                        <Tabs.Tab
                          onClick={() => setTab(Tab.Autotransfer)}
                          selected={tab === Tab.Autotransfer}
                          icon="arrow-right"
                        >
                          Autotransfer
                        </Tabs.Tab>
                        {active_preset.bellies.map((belly) => (
                          <Tabs.Tab
                            key={belly.ref}
                            selected={tab === Tab.Belly && !!belly.selected}
                            onClick={() => selectBelly(belly.ref)}
                          >
                            {belly.name}
                          </Tabs.Tab>
                        ))}
                      </>
                    ) : null}
                  </Tabs>
                </Stack.Item>
                <Stack.Divider />
                <Stack.Item>
                  <Button
                    disabled={!active_preset}
                    fluid
                    onClick={() => act('preset_save')}
                  >
                    Save Preset
                  </Button>
                </Stack.Item>
                <Stack.Item>
                  <Button
                    disabled={!active_preset}
                    fluid
                    onClick={() => {
                      act('preset_close');
                      setTab(Tab.Select);
                    }}
                  >
                    Close Preset
                  </Button>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            {tab === Tab.Select && <VorePresetSelector />}
            {tab === Tab.Edit && <VorePresetEditor />}
            {tab === Tab.Autotransfer && <VorePresetAutotransfer />}
            {tab === Tab.Belly && <VorePresetBellyEditor />}
          </Stack.Item>
        </Stack>
      </Stack.Item>
    </Stack>
  );
};

const VorePresetSelector = () => {
  const { act, data } = useBackendStrict<Data>();

  if (!data.belly_presets) {
    return <Section fill>Loading...</Section>;
  }

  return (
    <Section fill>
      <Box
        style={{
          display: 'grid',
          gridTemplateColumns: '1fr 1fr 1fr 1fr 1fr',
          gap: '4px',
        }}
      >
        {data.belly_presets.map((preset, index) => (
          <ImageButton
            fluid
            key={index}
            fallbackIcon={preset.icon}
            selected={data.active_preset?.name === preset.name}
            onClick={() => act('preset_load', { index: index + 1 })}
            height={5}
          >
            {preset.name}
          </ImageButton>
        ))}
        <ImageButton
          fluid
          fallbackIcon="plus"
          onClick={() => act('preset_new')}
          height={5}
        >
          Add New
        </ImageButton>
      </Box>
    </Section>
  );
};

const VorePresetEditor = () => {
  const { act, data } = useBackendStrict<Data>();
  const { active_preset } = data;

  if (!active_preset) {
    return <Section fill>No preset loaded.</Section>;
  }

  return (
    <Section fill scrollable>
      <LabeledList>
        <LabeledList.Item label="Name">
          <Input
            fluid
            value={active_preset.name}
            onChange={(name) => act('preset_rename', { name })}
          />
        </LabeledList.Item>
        <LabeledList.Item
          label={
            <a href="https://fontawesome.com/v6/search?ip=classic&ic=free-collection">
              Icon
            </a>
          }
          tooltip="Click here to see your options. Anything in free works."
        >
          <Input
            fluid
            value={active_preset.icon}
            onChange={(icon) => act('preset_set_icon', { icon })}
          />
        </LabeledList.Item>
        <LabeledList.Item label="Number of bellies">
          {active_preset.bellies.length}
        </LabeledList.Item>
        <LabeledList.Item label="Actions">
          <Stack vertical>
            <Stack.Item>
              <Button onClick={() => act('preset_apply')}>Apply Now</Button>
              <Button onClick={() => act('preset_overwrite_from_current')}>
                Overwrite with {data.our_bellies?.length || 'unk'} active
                bellies
              </Button>
              <Button>Duplicate</Button>
            </Stack.Item>
            <Stack.Item>
              <Button
                backgroundColor="bad"
                onClick={() => act('preset_delete_active')}
              >
                DELETE
              </Button>
            </Stack.Item>
          </Stack>
        </LabeledList.Item>
      </LabeledList>
      <Section mt={2} title="Character Slots">
        <Stack vertical>
          {active_preset.slots.map((slot) => (
            <Stack.Item key={slot.id}>
              <Button
                fluid
                icon="x"
                onClick={() => act('preset_del_slot', { slot: slot.id })}
              >
                #{slot.id} - {slot.name}
              </Button>
            </Stack.Item>
          ))}
          <Stack.Item>
            <Button fluid icon="plus" onClick={() => act('preset_add_slot')}>
              Add Slot
            </Button>
          </Stack.Item>
        </Stack>
      </Section>
    </Section>
  );
};

const VorePresetAutotransfer = () => {
  const { data } = useBackendStrict<Data>();

  return (
    <VoreAutotransferFlowchartContent
      our_bellies={data.active_preset!.bellies}
    />
  );
};

const VorePresetBellyEditor = () => {
  const { data } = useBackendStrict<Data>();
  const { selected, active_preset, persist_edit_mode } = data;

  const [editMode, toggleEditMode] = useState(false);

  if (!selected) {
    return (
      <Section fill scrollable>
        No belly selected.
      </Section>
    );
  }

  const bellyDropdownNames = active_preset?.bellies?.map((belly) => {
    return { displayText: belly.name, value: belly.ref };
  });

  return (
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
        bellyDropdownNames={bellyDropdownNames || []}
        belly={selected}
        editMode={editMode}
        isPresetEditor
      />
    </Section>
  );
};
