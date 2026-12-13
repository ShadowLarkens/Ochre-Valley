import { useState } from 'react';
import { useBackendStrict } from 'tgui/backend';
import { Section, Stack, Tabs } from 'tgui-core/components';

import { tabToNames } from '../../constants';
import type { Data, DropdownEntry, SelectedData } from '../../types';
import { VoreContentsPanel } from './tabs/ContentTab/VoreContentsPanel';
import { VoreSelectedBellyDescriptions } from './tabs/DescriptionTab/VoreSelectedBellyDescriptions';
import { VoreSelectedBellyInteractions } from './tabs/InteractionTab/VoreSelectedBellyInteractions';
import { VoreSelectedBellyLiquidOptions } from './tabs/LiquidTab/VoreSelectedBellyLiquidOptions';
import { VoreSelectedBellyOptions } from './tabs/OptionTab/VoreSelectedBellyOptions';
import { VoreSelectedBellyVisuals } from './tabs/VisualTab/VoreSelectedBellyVisuals';
import { VoreSelectedBellyControls } from './tabs/VoreSelectedBellyControls';
import { VoreSelectedBellySounds } from './tabs/VoreSelectedBellySounds';

export const VoreBellyUI = (props: {
  bellyDropdownNames: DropdownEntry[];
  belly: SelectedData;
  editMode: boolean;
  isPresetEditor?: boolean;
}) => {
  const { act, data } = useBackendStrict<Data>();
  const { bellyDropdownNames, belly, editMode, isPresetEditor } = props;
  const { active_vore_tab: activeVoreTab } = data;
  const {
    belly_name,
    display_name,
    belly_mode_data,
    belly_description_data,
    belly_option_data,
    belly_sound_data,
    belly_visual_data,
    belly_interaction_data,
    belly_liquid_data,
    contents,
    content_length,
  } = belly;

  const [targetBelly, setTargetBelly] = useState('');

  const tabs: (React.JSX.Element | undefined)[] = [];

  tabs[0] = belly_mode_data && (
    <VoreSelectedBellyControls
      editMode={editMode}
      bellyDropdownNames={bellyDropdownNames}
      belly_name={belly_name}
      display_name={display_name}
      bellyModeData={belly_mode_data}
      isPresetEditor={isPresetEditor}
    />
  );
  tabs[1] = belly_description_data && (
    <VoreSelectedBellyDescriptions
      editMode={editMode}
      bellyDescriptionData={belly_description_data}
    />
  );
  tabs[2] = belly_option_data && (
    <VoreSelectedBellyOptions
      editMode={editMode}
      bellyOptionData={belly_option_data}
    />
  );
  tabs[3] = belly_sound_data && (
    <VoreSelectedBellySounds
      editMode={editMode}
      bellySoundData={belly_sound_data}
    />
  );
  tabs[4] = belly_visual_data && (
    <VoreSelectedBellyVisuals
      editMode={editMode}
      belly_name={belly_name}
      bellyVisualData={belly_visual_data}
    />
  );
  tabs[5] = belly_interaction_data && (
    <VoreSelectedBellyInteractions
      editMode={editMode}
      bellyDropdownNames={bellyDropdownNames}
      bellyInteractData={belly_interaction_data}
    />
  );
  tabs[6] = (
    <VoreContentsPanel
      outside
      targetBelly={targetBelly}
      onTargetBely={setTargetBelly}
      bellyDropdownNames={bellyDropdownNames}
      contents={contents}
    />
  );
  tabs[7] = belly_liquid_data && (
    <VoreSelectedBellyLiquidOptions
      editMode={editMode}
      bellyLiquidData={belly_liquid_data}
    />
  );

  // Presets have no contents. The selected tab is shared with Active Bellies, so it can arrive as 6
  const shownTab =
    isPresetEditor && activeVoreTab === 6 ? 0 : activeVoreTab || 0;

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Tabs m={0}>
          {tabToNames.map((name, index) => {
            const disabled = isPresetEditor && index === 6;
            return (
              <Tabs.Tab
                key={name}
                selected={shownTab === index}
                opacity={disabled ? 0.4 : 1}
                style={disabled ? { cursor: 'default' } : undefined}
                onClick={() => {
                  if (!disabled) {
                    act('change_vore_tab', { tab: index });
                  }
                }}
              >
                {tabToNames[index]}
                {index === 6 && !disabled && `(${content_length})`}
              </Tabs.Tab>
            );
          })}
        </Tabs>
      </Stack.Item>
      <Stack.Item grow>
        <Section
          noTopPadding
          m={0}
          p={1}
          fill
          fitted
          scrollable={shownTab !== 6}
        >
          {tabs[shownTab] || 'Error'}
        </Section>
      </Stack.Item>
    </Stack>
  );
};
