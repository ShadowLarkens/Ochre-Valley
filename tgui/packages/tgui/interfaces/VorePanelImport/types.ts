export type ServerData = {
  presets: { name: string; icon: string; filename: string }[] | null;
};

export type ImportData = DesiredData | Record<string, unknown>;

export type Belly = { name: string } & Record<string, string | number | null>;

export type Preset = {
  name: string;
  icon?: string;
  slots?: number[];
  bellies: Belly[];
};

export type DesiredData = Record<
  string,
  {
    bellies: Belly[];
    presets?: Preset[];
    soulcatcher?: Record<string, string | number | null>;
    version?: string;
    repo?: string;
  }
>;
