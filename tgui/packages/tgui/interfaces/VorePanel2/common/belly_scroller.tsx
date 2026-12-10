import { Tabs } from 'tgui-core/components';

interface Belly {
  name: string;
  ref: string;
  selected?: boolean;
}

type BellyScrollerProps = {
  bellies: Belly[];
  showSavePreset?: boolean;
  onClickBelly: (belly: string) => void;
  onAdd: () => void;
  onSavePreset: () => void;
};

export const BellyScroller = (props: BellyScrollerProps) => {
  const { bellies, showSavePreset, onClickBelly, onAdd, onSavePreset } = props;

  return (
    <Tabs vertical>
      {bellies.map((belly, i) => (
        <Tabs.Tab
          key={`${belly.name}${i}`}
          onClick={() => onClickBelly(belly.ref)}
          selected={belly.selected}
        >
          {belly.name}
        </Tabs.Tab>
      ))}
      <Tabs.Tab icon="plus" onClick={onAdd}>
        Add New
      </Tabs.Tab>
      {showSavePreset ? (
        <Tabs.Tab icon="star" onClick={onSavePreset}>
          Save Preset
        </Tabs.Tab>
      ) : null}
    </Tabs>
  );
};
