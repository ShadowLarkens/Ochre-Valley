import { useBackend } from 'tgui/backend';
import { Section, Stack } from 'tgui-core/components';
import { LoadingHandler } from '../common/loading_handler';
import { ScrollSpyTabs } from '../common/ScrollSpy';
import { useDataRequest } from '../data_request';
import { VorePreferences, type VorePreferencesSection } from './prefs/types';

export const Home = () => {
  return (
    <Stack fill>
      <Stack.Item basis="10%">
        <ScrollSpyTabs
          headings={VorePreferences.map((v) => ({ id: v.id, name: v.heading }))}
        />
      </Stack.Item>
      <Stack.Item grow>
        <Preferences />
      </Stack.Item>
    </Stack>
  );
};

const Preferences = () => {
  const { act } = useBackend();
  const dr = useDataRequest(['vore.prefs.prefs']);
  if (!dr.result) {
    return <LoadingHandler dr={dr} />;
  }

  const { prefs } = dr.result;

  return (
    <Section fill scrollable>
      <Section id="vorepanel-home" title="Home">
        Meow
      </Section>
      {VorePreferences.map((v) => (
        <VorePreferenceSection key={v.id} section={v} />
      ))}
    </Section>
  );
};

const VorePreferenceSection = (props: { section: VorePreferencesSection }) => {
  const { section } = props;
  return (
    <Section title={section.heading} id={section.id}>
      {section.children
        ? section.children.map((child) => (
            <VorePreferenceSection key={child.id} section={child} />
          ))
        : null}
    </Section>
  );
};
