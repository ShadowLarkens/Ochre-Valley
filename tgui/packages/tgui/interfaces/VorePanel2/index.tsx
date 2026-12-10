import { useBackendStrict } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { useDataRequest } from './data_request';
import type { VorePanelData } from './types';

export const VorePanel2 = () => {
  const { act, data } = useBackendStrict<VorePanelData>();
  const requested = useDataRequest([
    'general.real_name',
    'general.host_mobtype',
  ]);

  return (
    <Window width={1280} height={720}>
      <Window.Content>Meow {JSON.stringify(requested)}~</Window.Content>
    </Window>
  );
};
