import { useSharedState } from 'tgui/backend';
import { Section, Stack } from 'tgui-core/components';
import { BellyScroller } from '../common/belly_scroller';
import { LoadingHandler } from '../common/loading_handler';
import { useDataRequest } from '../data_request';

export const ActiveBellies = () => {
  const dr = useDataRequest(['vore.all_bellies.all_bellies']);
  if (!dr.result) {
    return <LoadingHandler dr={dr} />;
  }

  const { all_bellies } = dr.result!;
  if (!all_bellies?.length) {
    return (
      <Section fill m={1}>
        No bellies found. This means your current mob type does not support
        having a belly.
      </Section>
    );
  }

  const [selectedRef, setSelectedRef] = useSharedState<string | null>(
    'inspected-active-belly',
    all_bellies[0].ref,
  );
  const selected = all_bellies.find((v) => v.ref === selectedRef)!;

  const scroller_bellies = all_bellies.map((v) => ({
    ...v,
    selected: v.ref === selectedRef,
  }));

  return (
    <Section fill m={1}>
      <Stack fill>
        <Stack.Item width={15}>
          <BellyScroller
            bellies={scroller_bellies}
            showSavePreset
            onClickBelly={(ref) => {
              setSelectedRef(ref);
            }}
            onAdd={() => {}}
            onSavePreset={() => {}}
          />
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>{selected.name}</Stack.Item>
      </Stack>
    </Section>
  );
};
