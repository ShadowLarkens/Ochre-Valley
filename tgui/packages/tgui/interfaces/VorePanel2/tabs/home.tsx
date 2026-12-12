import { createRef, type RefObject, useRef, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Section, Stack } from 'tgui-core/components';
import { LoadingHandler } from '../common/loading_handler';
import { ScrollSpyTabs } from '../common/ScrollSpy';
import { useDataRequest } from '../data_request';
import {
  type PrefEntry,
  type PrefEntryToggle,
  PrefType,
  VorePreferences,
  VorePreferencesFlat,
  type VorePreferencesSection,
} from './prefs/types';

type SectionRefs = Record<
  string,
  {
    name: string;
    level: number;
    ref: RefObject<HTMLDivElement | null>;
  }
>;

export const Home = () => {
  const scrollerRef = useRef<HTMLDivElement | null>(null);
  const [sectionRefs, _setSectionRefs] = useState<SectionRefs>({
    ...{ home: { name: 'Home', level: 0, ref: createRef() } },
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
    <Stack fill>
      <Stack.Item basis="10%">
        <ScrollSpyTabs
          root={scrollerRef.current}
          headings={Object.entries(sectionRefs).map(([id, value]) => ({
            element: value.ref.current,
            name: value.name,
            level: value.level,
          }))}
        />
      </Stack.Item>
      <Stack.Item grow>
        <Preferences sectionRefs={sectionRefs} scrollerRef={scrollerRef} />
      </Stack.Item>
    </Stack>
  );
};

const Preferences = (props: {
  sectionRefs: SectionRefs;
  scrollerRef: RefObject<HTMLDivElement | null>;
}) => {
  const { sectionRefs, scrollerRef } = props;
  const dr = useDataRequest(['vore.prefs.prefs']);
  if (!dr.result) {
    return <LoadingHandler dr={dr} />;
  }

  const { prefs } = dr.result;

  return (
    <Section fill scrollable ref={scrollerRef}>
      <Section title="Home" ref={sectionRefs.home.ref}>
        Home
      </Section>
      {VorePreferences.map((v) => (
        <VorePreferenceSection
          key={v.id}
          section={v}
          sectionRefs={sectionRefs}
          prefs={prefs}
        />
      ))}
    </Section>
  );
};

const VorePreferenceSection = (props: {
  section: VorePreferencesSection;
  sectionRefs: SectionRefs;
  prefs: Record<string, string | number | null>;
}) => {
  const { section, sectionRefs, prefs } = props;
  return (
    <div ref={sectionRefs[section.id].ref}>
      <Section title={section.heading}>
        {section.content ? (
          <PrefContent prefs={prefs} prefEntries={section.content} />
        ) : null}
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

const PrefContent = (props: {
  prefs: Record<string, string | number | null>;
  prefEntries: PrefEntry[];
}) => {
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

const PrefGeneric = (props: {
  entry: PrefEntry;
  prefs: Record<string, string | number | null>;
}) => {
  const { entry, prefs } = props;
  switch (entry.type) {
    case PrefType.Toggle:
      return <PrefToggle entry={entry} pref={prefs[entry.key]} />;
    default:
      return <PrefUnknown entry={entry} />;
  }
};

const PrefToggle = (props: {
  entry: PrefEntryToggle;
  pref: string | number | null;
}) => {
  const { act } = useBackend();
  const { entry, pref } = props;
  const enabled = !!pref;
  return (
    <Box>
      <Button.Checkbox
        checked={enabled}
        fluid
        onClick={() => act(entry.action)}
        tooltip={
          entry.tooltip.main || enabled
            ? entry.tooltip.disable
            : entry.tooltip.enable
        }
      >
        {enabled ? entry.content.enabled : entry.content.disabled}
      </Button.Checkbox>
    </Box>
  );
};

const PrefUnknown = (props: { entry: PrefEntry }) => {
  return <Box>Unknown: {JSON.stringify(props)}</Box>;
};
