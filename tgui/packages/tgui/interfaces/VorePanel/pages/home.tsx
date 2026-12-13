import { createRef, type RefObject, useRef, useState } from 'react';
import { useBackendStrict } from 'tgui/backend';
import { Box, Section, Stack } from 'tgui-core/components';
import { ScrollSpyTabs } from '../helpers/ScrollSpy';
import type { Data, PrefData } from '../types';
import { VoreUserGeneral } from '../VorePanelMainTabs/VoreUserGeneral';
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
  const { data } = useBackendStrict<Data>();
  const { our_bellies, prefs, general_pref_data, presets } = data;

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
            root={scrollableRoot.current}
            headings={Object.entries(sectionRefs).map(([id, value]) => ({
              element: value.ref.current,
              name: value.name,
              level: value.level,
            }))}
          />
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>
          <Section ref={scrollableRoot} fill scrollable>
            {general_pref_data && our_bellies ? (
              <VoreUserGeneral
                general_pref_data={general_pref_data}
                our_bellies={our_bellies}
                presets={presets}
              />
            ) : undefined}
            <Preferences sectionRefs={sectionRefs} />
          </Section>
        </Stack.Item>
      </Stack>
    </Section>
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
