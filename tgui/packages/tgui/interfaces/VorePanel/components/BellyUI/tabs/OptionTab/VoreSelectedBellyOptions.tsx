import { Stack } from 'tgui-core/components';

import type { BellyOptionData } from '../../../../types';
import { BellyOptionsLeft } from './BellyOptionsLeft';
import { BellyOptionsRight } from './BellyOptionsRight';
import { VoreSelectedWhitelist } from './VoreSelectedWhitelist';

export const VoreSelectedBellyOptions = (props: {
  editMode: boolean;
  bellyOptionData: BellyOptionData;
}) => {
  const { editMode, bellyOptionData } = props;
  const { vorespawn_blacklist, vorespawn_whitelist, vorespawn_absorbed } =
    bellyOptionData;

  return (
    <Stack vertical>
      <Stack.Item>
        <Stack>
          <Stack.Item grow>
            <BellyOptionsLeft
              editMode={editMode}
              bellyOptionData={bellyOptionData}
            />
          </Stack.Item>
          <Stack.Item>
            <BellyOptionsRight
              editMode={editMode}
              bellyOptionData={bellyOptionData}
            />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item mt={2}>
        <VoreSelectedWhitelist
          editMode={editMode}
          vorespawnBlacklist={vorespawn_blacklist}
          vorespawnWhitelist={vorespawn_whitelist}
          vorespawnAbsorbed={vorespawn_absorbed}
        />
      </Stack.Item>
    </Stack>
  );
};
