import { useBackend, useSharedState } from 'tgui/backend';
import { Section, Stack } from 'tgui-core/components';
import { BellyScroller } from '../common/belly_scroller';
import { BellyUI } from '../common/belly_ui';
import { LoadingHandler } from '../common/loading_handler';
import { useDataRequest } from '../data_request';

export const ActiveBellies = () => {
  const { act } = useBackend();
  const dr = useDataRequest(['vore.all_bellies.all_bellies']);
  if (!dr.result) {
    return <LoadingHandler dr={dr} />;
  }

  const { all_bellies } = dr.result;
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
              act('set_selected_belly', { ref });
            }}
            onAdd={() => {}}
            onSavePreset={() => {}}
          />
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>
          <BellyUI showControls />
        </Stack.Item>
      </Stack>
    </Section>
  );
};
