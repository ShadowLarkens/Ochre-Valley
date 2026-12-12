import { Section } from 'tgui-core/components';
import { useDataRequest } from '../data_request';
import { LoadingHandler } from './loading_handler';

export const BellyUI = (props: { showControls?: boolean }) => {
  const dr = useDataRequest([
    'vore.selected_belly.basics.selected_belly_basics',
  ]);
  if (!dr.result) {
    return <LoadingHandler dr={dr} />;
  }

  const { selected_belly_basics } = dr.result;

  return (
    <Section
      fill
      title={`${selected_belly_basics.name} (${selected_belly_basics.display_name})`}
    >
      Meow
    </Section>
  );
};
