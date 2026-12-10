import { Icon, Stack } from 'tgui-core/components';
import type { UseDataRequestReturn } from '../data_request';

type LoadingHandlerProps = {
  dr: UseDataRequestReturn<any>;
};

export const LoadingHandler = (props: LoadingHandlerProps) => {
  const { dr } = props;
  if (dr.result) {
    return null;
  }

  return dr.errors.length ? (
    <Stack
      width="100%"
      height="100%"
      align="center"
      justify="center"
      vertical
      color="bad"
    >
      <Stack.Item>
        <Icon name="x" size={4} />
      </Stack.Item>
      <Stack.Item preserveWhitespace>
        UNABLE TO LOAD UI Due to the following data validation errors:{'\n'}-{' '}
        {dr.errors.join('\n\t-')}
      </Stack.Item>
    </Stack>
  ) : (
    <Stack width="100%" height="100%" align="center" justify="center" vertical>
      <Stack.Item>
        <Icon name="refresh" size={4} spin />
      </Stack.Item>
      <Stack.Item>Loading...</Stack.Item>
    </Stack>
  );
};
