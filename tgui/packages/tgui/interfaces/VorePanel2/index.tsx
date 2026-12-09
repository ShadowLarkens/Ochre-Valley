import { useBackendStrict } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { useDataRequest } from './data_request';
import { GeneralRequestableData } from './requestable_data';
import type { VorePanelData } from './types';

export const VorePanel2 = () => {
  const { act, data } = useBackendStrict<VorePanelData>();
  const requested = useDataRequest([GeneralRequestableData.real_name]);

  return (
    <Window width={1280} height={720}>
      <Window.Content>Meow {requested}~</Window.Content>
    </Window>
  );
};
