import { createRef, type RefObject, useRef, useState } from 'react';
import { useBackendStrict } from 'tgui/backend';
import {
  Box,
  Button,
  Divider,
  Dropdown,
  LabeledList,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import { capitalize } from 'tgui-core/string';
import { VorePanelEditDropdown } from '../components/editors/VorePanelEditDropdown';
import { ScrollSpyTabs } from '../components/ScrollSpy';
import { VoreUserPreferencesSpont } from '../components/VoreUserPreferencesSpont';
import type { Data, PrefData } from '../types';
import { VoreActiveTab } from '../types';
import {
  VorePreferences,
  VorePreferencesFlat,
  type VorePreferencesSection,
} from './home/preference_sections';
import { type PrefEntry, PrefGeneric } from './home/preference_types';

type SectionRefs = Record<
  string,
  {
    name: string;
    level: number;
    ref: RefObject<HTMLDivElement | null>;
  }
>;

export const VoreHomepage = () => {
  const { act, data } = useBackendStrict<Data>();
  const { is_vore_charmob } = data;

  const scrollableRoot = useRef<HTMLDivElement>(null);
  const [sectionRefs, _setSectionRefs] = useState<SectionRefs>({
    home: { name: 'Home', level: 0, ref: createRef() },
    ...VorePreferencesFlat.reduce((acc: SectionRefs, section) => {
      acc[section.id] = {
        name: section.heading,
        level: section.level,
        ref: createRef(),
      };
      return acc;
    }, {}),
  });

  return (
    <Section fill>
      <Stack fill>
        <Stack.Item basis="15%">
          <ScrollSpyTabs
            root={scrollableRoot}
            headings={Object.entries(sectionRefs).map(([id, value]) => ({
              element: value.ref,
              name: value.name,
              level: value.level,
            }))}
          />
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>
          <Section ref={scrollableRoot} fill scrollable>
            {!is_vore_charmob ? (
              <NoticeBox>
                Preferences will not be saved as this character does not match
                your currently loaded preferences slot.
              </NoticeBox>
            ) : null}
            <Home sectionRefs={sectionRefs} />
            <Preferences sectionRefs={sectionRefs} />
            <Divider />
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

const Home = (props: { sectionRefs: SectionRefs }) => {
  const { act, data } = useBackendStrict<Data>();
  const { our_bellies, general_pref_data } = data;
  const { sectionRefs } = props;

  if (!our_bellies || !general_pref_data) {
    return (
      <Section ref={sectionRefs.home.ref} title="Home">
        Loading...
      </Section>
    );
  }

  const active_belly = our_bellies.find((v) => v.active);
  if (!active_belly) {
    return (
      <Section ref={sectionRefs.home.ref} title="Home">
        No active belly found! Home shortcuts disabled.
      </Section>
    );
  }

  const currentPreyString = () => {
    const data = our_bellies.reduce(
      (acc, v) => {
        if (v.contents) {
          acc.prey += v.contents;
          acc.bellies += 1;
        }
        return acc;
      },
      { prey: 0, bellies: 0 },
    );

    return `${data.prey || 0} across ${data.bellies || 0} bellies.`;
  };

  const active_belly_dropdown = our_bellies.map((v) => ({
    displayText: v.name,
    value: v.ref,
  }));

  const active_belly_dropdown_selected = active_belly_dropdown.find(
    (v) => v.value === active_belly.ref,
  )!;

  const getBellies = our_bellies.map((belly) => {
    return belly.display_name ? belly.display_name : belly.name;
  });
  const locationNames = [...getBellies, 'Current Selected'];
  const capitalizedName = active_belly && capitalize(active_belly.name);

  return (
    <>
      <Section ref={sectionRefs.home.ref} title="Home">
        <LabeledList>
          <LabeledList.Item label="Belly Rub Target">
            <VorePanelEditDropdown
              action={'set_belly_rub'}
              icon="crosshairs"
              editMode={true}
              options={locationNames}
              entry={
                general_pref_data.belly_rub_target
                  ? general_pref_data.belly_rub_target
                  : `Current Selected (${capitalizedName})`
              }
            />
          </LabeledList.Item>
          <LabeledList.Item
            label="Active Belly"
            tooltip="This is the belly that prey will go into when you vore them."
          >
            <Stack>
              <Stack.Item grow>
                <Dropdown
                  icon="crosshairs"
                  fluid
                  displayText={active_belly_dropdown_selected.displayText}
                  options={active_belly_dropdown}
                  selected={active_belly_dropdown_selected}
                  onSelected={(v) => {
                    act('bellypick_active', { bellypick: v });
                  }}
                />
              </Stack.Item>
              <Stack.Item>
                <Button
                  onClick={() => {
                    act('change_tab', { tab: VoreActiveTab.MobBellies });
                    act('bellypick', { bellypick: active_belly.ref });
                  }}
                >
                  Jump to
                </Button>
              </Stack.Item>
            </Stack>
          </LabeledList.Item>
          <LabeledList.Item label="Current Prey">
            {currentPreyString()}
          </LabeledList.Item>
        </LabeledList>
      </Section>
      <VoreUserPreferencesSpont
        active_belly={general_pref_data.active_belly}
        our_bellies={our_bellies}
        spont_rear={general_pref_data.spont_rear}
        spont_front={general_pref_data.spont_front}
        spont_left={general_pref_data.spont_left}
        spont_right={general_pref_data.spont_right}
      />
    </>
  );
};

const Preferences = (props: { sectionRefs: SectionRefs }) => {
  const { data } = useBackendStrict<Data>();
  const { prefs } = data;
  const { sectionRefs } = props;

  if (!prefs) {
    return <Section>Loading...</Section>;
  }

  return VorePreferences.map((v) => (
    <VorePreferenceSection
      key={v.id}
      section={v}
      sectionRefs={sectionRefs}
      prefs={prefs!}
    />
  ));
};

const VorePreferenceSection = (props: {
  section: VorePreferencesSection;
  sectionRefs: SectionRefs;
  prefs: PrefData;
}) => {
  const { section, sectionRefs, prefs } = props;
  const Component = section.component;
  return (
    <div ref={sectionRefs[section.id].ref}>
      <Section title={section.heading}>
        {section.content ? (
          <PrefContent prefs={prefs} prefEntries={section.content} />
        ) : null}
        {Component ? <Component prefs={prefs} /> : null}
        {section.children
          ? section.children.map((child) => (
              <VorePreferenceSection
                key={child.id}
                section={child}
                sectionRefs={sectionRefs}
                prefs={prefs}
              />
            ))
          : null}
      </Section>
    </div>
  );
};

const PrefContent = (props: { prefs: PrefData; prefEntries: PrefEntry[] }) => {
  const { prefs, prefEntries } = props;
  const elements = prefEntries.map((v, i) => (
    <PrefGeneric key={i} entry={v} prefs={prefs} />
  ));

  return (
    <Box
      style={{
        display: 'grid',
        gridTemplateColumns: '1fr 1fr 1fr',
        gap: '4px',
      }}
    >
      {elements}
    </Box>
  );
};
