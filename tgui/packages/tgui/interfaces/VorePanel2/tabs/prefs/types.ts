//! Prefs are sent to us in a Record<string, string | number>, it is up to us
//! to define what editor we use for each key.

export enum Category {
  Prey = 'Prey',
  Pred = 'Pred',
  Both = 'Prey & Pred',
  Other = 'Other',
}

export const AllCategories = [
  Category.Both,
  Category.Pred,
  Category.Prey,
  Category.Other,
];

export enum PrefType {
  Toggle,
  Number,
}

export type PrefEntryToggle = {
  type: PrefType.Toggle;
  key: string;
  action: string;
  tooltip: { main: string; enable: string; disable: string };
  content: { enabled: string; disabled: string };
};

export type PrefEntry =
  | PrefEntryToggle
  | {
      type: PrefType.Number;
    };

export type VorePreferencesSection = {
  heading: string;
  id: string;
  content?: PrefEntry[];
  children?: VorePreferencesSection[];
};

export type PrefToggleData = {
  action: string;
  category: Category;
  tooltip: { main: string; enable: string; disable: string };
  content: { enabled: string; disabled: string };
};

export const PreferenceToggles: Record<string, PrefToggleData> = {
  digestable: {
    action: 'toggle_digest',
    category: Category.Prey,
    tooltip: {
      main: "This button is for those who don't like being digested. It can make you undigestable.",
      enable: 'Click here to allow digestion.',
      disable: 'Click here to prevent digestion.',
    },
    content: {
      enabled: 'Digestion Allowed',
      disabled: 'No Digestion',
    },
  },
  absorbable: {
    action: 'toggle_absorbable',
    category: Category.Prey,
    tooltip: {
      main: "This button allows preds to know whether you prefer or don't prefer to be absorbed.",
      enable: 'Click here to allow being absorbed.',
      disable: 'Click here to disallow being absorbed.',
    },
    content: {
      enabled: 'Absorption Allowed',
      disabled: 'No Absorption',
    },
  },
  devourable: {
    action: 'toggle_devour',
    category: Category.Prey,
    tooltip: {
      main: 'This button is to toggle your ability to be devoured by others.',
      enable: 'Click here to allow being devoured.',
      disable: 'Click here to prevent being devoured.',
    },
    content: {
      enabled: 'Devouring Allowed',
      disabled: 'No Devouring',
    },
  },
  allowmobvore: {
    action: 'toggle_mobvore',
    category: Category.Prey,
    tooltip: {
      main: "This button is for those who don't like being eaten by mobs.",
      enable: 'Click here to allow being eaten by mobs.',
      disable: 'Click here to prevent being eaten by mobs.',
    },
    content: {
      enabled: 'Mobs eating you allowed',
      disabled: 'No Mobs eating you',
    },
  },
  allowtemp: {
    action: 'toggle_allowtemp',
    category: Category.Prey,
    tooltip: {
      main: "This button is for those who don't want to be affected by belly temperature, as temperature can be deadly.",
      enable: 'Click here to be affected by belly temperature.',
      disable: 'Click here to not be affected by belly temperature.',
    },
    content: {
      enabled: 'Affected By Temperature',
      disabled: 'Immune To Temperature',
    },
  },
  feeding: {
    action: 'toggle_feed',
    category: Category.Both,
    tooltip: {
      main: 'This button is to toggle your ability to be fed to or by others vorishly.',
      enable: 'Click here to allow being fed to/by other people.',
      disable: 'Click here to prevent being fed to/by other people.',
    },
    content: {
      enabled: 'Feeding Allowed',
      disabled: 'No Feeding',
    },
  },
  permit_healbelly: {
    action: 'toggle_healbelly',
    category: Category.Prey,
    tooltip: {
      main: "This button is for those who don't like healbelly used on them as a mechanic.",
      enable: 'Click here to allow being heal-bellied.',
      disable: 'Click here to prevent being heal-bellied.',
    },
    content: {
      enabled: 'Heal-bellies Allowed',
      disabled: 'No Heal-bellies',
    },
  },
  can_be_drop_prey: {
    action: 'toggle_dropnom_prey',
    category: Category.Prey,
    tooltip: {
      main:
        'This toggle is for spontaneous, environment related vore' +
        ' as prey, including drop-noms, teleporters, etc.',
      enable: 'Click here to allow being spontaneous prey.',
      disable: 'Click here to prevent being spontaneous prey.',
    },
    content: {
      enabled: 'Spontaneous Prey Enabled',
      disabled: 'Spontaneous Prey Disabled',
    },
  },
  can_be_drop_pred: {
    action: 'toggle_dropnom_pred',
    category: Category.Pred,
    tooltip: {
      main:
        'This toggle is for spontaneous, environment related vore' +
        ' as a predator, including drop-noms, teleporters, etc.',
      enable: 'Click here to allow being spontaneous pred.',
      disable: 'Click here to prevent being spontaneous pred.',
    },
    content: {
      enabled: 'Spontaneous Pred Enabled',
      disabled: 'Spontaneous Pred Disabled',
    },
  },
  can_be_afk_prey: {
    action: 'toggle_afk_prey',
    category: Category.Prey,
    tooltip: {
      main:
        'This toggle is for vore interactions as prey while you' +
        ' are disconnected or inactive for a period of time.',
      enable: 'Click here to allow being AFK prey.',
      disable: 'Click here to prevent being AFK prey.',
    },
    content: {
      enabled: 'AFK Prey Enabled',
      disabled: 'AFK Prey Disabled',
    },
  },
  can_be_afk_pred: {
    action: 'toggle_afk_pred',
    category: Category.Pred,
    tooltip: {
      main:
        'This toggle is for vore interactions as pred while you' +
        ' are disconnected or inactive for a period of time.',
      enable: 'Click here to allow being AFK pred.',
      disable: 'Click here to prevent being AFK pred.',
    },
    content: {
      enabled: 'AFK Pred Enabled',
      disabled: 'AFK Pred Disabled',
    },
  },
  drop_vore: {
    action: 'toggle_drop_vore',
    category: Category.Both,
    tooltip: {
      main:
        'Allows for dropnom spontaneous vore to occur. ' +
        'Note, you still need spontaneous vore pred and/or prey enabled.',
      enable: 'Click here to allow for dropnoms.',
      disable: 'Click here to disable dropnoms.',
    },
    content: {
      enabled: 'Drop Noms Enabled',
      disabled: 'Drop Noms Disabled',
    },
  },
  slip_vore: {
    action: 'toggle_slip_vore',
    category: Category.Both,
    tooltip: {
      main:
        'Allows for slip related spontaneous vore to occur. ' +
        'Note, you still need spontaneous vore pred and/or prey enabled.',
      enable: 'Click here to allow for slip vore.',
      disable: 'Click here to disable slip vore.',
    },
    content: {
      enabled: 'Slip Vore Enabled',
      disabled: 'Slip Vore Disabled',
    },
  },
  stumble_vore: {
    action: 'toggle_stumble_vore',
    category: Category.Both,
    tooltip: {
      main:
        'Allows for stumble related spontaneous vore to occur. If enabled with throw vore, allows for vore to occur if you dodge into someone. ' +
        ' Note, you still need spontaneous vore pred and/or prey enabled.',
      enable: 'Click here to allow for stumble vore.',
      disable: 'Click here to disable stumble vore.',
    },
    content: {
      enabled: 'Stumble Vore Enabled',
      disabled: 'Stumble Vore Disabled',
    },
  },
  throw_vore: {
    action: 'toggle_throw_vore',
    category: Category.Both,
    tooltip: {
      main:
        'Allows for throw related spontaneous vore to occur. ' +
        ' Note, you still need spontaneous vore pred and/or prey enabled.',
      enable: 'Click here to allow for throw vore.',
      disable: 'Click here to disable throw vore.',
    },
    content: {
      enabled: 'Throw Vore Enabled',
      disabled: 'Throw Vore Disabled',
    },
  },
  phase_vore: {
    action: 'toggle_phase_vore',
    category: Category.Both,
    tooltip: {
      main:
        'Allows for phasing related spontaneous vore to occur. ' +
        ' Note, you still need spontaneous vore pred and/or prey enabled.',
      enable: 'Click here to allow for phase vore.',
      disable: 'Click here to disable phase vore.',
    },
    content: {
      enabled: 'Phase Vore Enabled',
      disabled: 'Phase Vore Disabled',
    },
  },
  food_vore: {
    action: 'toggle_food_vore',
    category: Category.Both,
    tooltip: {
      main:
        'Allows for food related spontaneous vore to occur. ' +
        ' Note, you still need spontaneous vore pred and/or prey enabled.',
      enable: 'Click here to allow for food vore.',
      disable: 'Click here to disable food vore.',
    },
    content: {
      enabled: 'Food Vore Enabled',
      disabled: 'Food Vore Disabled',
    },
  },
  consume_liquid_belly: {
    action: 'toggle_consume_liquid_belly',
    category: Category.Prey,
    tooltip: {
      main: 'Allows you to consume reagents produced by bellies.',
      enable: 'Click here to allow consuming belly reagents.',
      disable: 'Click here to disallow consuming belly reagents.',
    },
    content: {
      enabled: 'Consuming Belly Reagents Enabled',
      disabled: 'Consuming Belly Reagents Disabled',
    },
  },
  digest_pain: {
    action: 'toggle_digest_pain',
    category: Category.Prey,
    tooltip: {
      main:
        'Allows for pain messages to show when being digested. ' +
        ' Can be toggled off to disable pain messages.',
      enable: 'Click here to allow for digestion pain.',
      disable: 'Click here to disable digestion pain.',
    },
    content: {
      enabled: 'Digestion Pain Enabled',
      disabled: 'Digestion Pain Disabled',
    },
  },
  latejoin_vore: {
    action: 'toggle_latejoin_vore',
    category: Category.Pred,
    tooltip: {
      main: 'Toggle late join vore spawnpoint.',
      enable: 'Click here to turn on vorish spawnpoint.',
      disable: 'Click here to turn off vorish spawnpoint.',
    },
    content: {
      enabled: 'Vore Spawn Pred Enabled',
      disabled: 'Vore Spawn Pred Disabled',
    },
  },
  latejoin_prey: {
    action: 'toggle_latejoin_prey',
    category: Category.Prey,
    tooltip: {
      main: 'Toggle late join preds spawning on you.',
      enable: 'Click here to turn on preds spawning around you.',
      disable: 'Click here to turn off preds spawning around you.',
    },
    content: {
      enabled: 'Vore Spawn Prey Enabled',
      disabled: 'Vore Spawn Prey Disabled',
    },
  },
  noisy: {
    action: 'toggle_noisy',
    category: Category.Other,
    tooltip: {
      main: 'Toggle audible hunger noises.',
      enable: 'Click here to turn on hunger noises.',
      disable: 'Click here to turn off hunger noises.',
    },
    content: {
      enabled: 'Hunger Noises Enabled',
      disabled: 'Hunger Noises Disabled',
    },
  },
  noisy_full: {
    action: 'toggle_noisy_full',
    category: Category.Other,
    tooltip: {
      main: 'Toggle belching while full.',
      enable: 'Click here to turn on belching while full.',
      disable: 'Click here to turn off belching while full.',
    },
    content: {
      enabled: 'Belching Enabled',
      disabled: 'Belching Disabled',
    },
  },
  resizable: {
    action: 'toggle_resize',
    category: Category.Other,
    tooltip: {
      main: 'This button is to toggle your ability to be resized by others.',
      enable: 'Click here to allow being resized.',
      disable: 'Click here to prevent being resized.',
    },
    content: {
      enabled: 'Resizing Allowed',
      disabled: 'No Resizing',
    },
  },
  step_mechanics_active: {
    action: 'toggle_steppref',
    category: Category.Other,
    tooltip: {
      main: '',
      enable:
        'You will not participate in step mechanics.' +
        ' Click to enable step mechanics.',
      disable:
        'This setting controls whether or not you participate in size-based step mechanics.' +
        ' Includes both stepping on others, as well as getting stepped on. Click to disable step mechanics.',
    },
    content: {
      enabled: 'Step Mechanics Enabled',
      disabled: 'Step Mechanics Disabled',
    },
  },
  show_vore_fx: {
    action: 'toggle_fx',
    category: Category.Prey,
    tooltip: {
      main: '',
      enable:
        'Regardless of Predator Setting, you will not see their FX settings.' +
        ' Click this to enable showing FX.',
      disable:
        'This setting controls whether or not a pred is allowed to mess with your HUD and fullscreen overlays.' +
        ' Click to disable all FX.',
    },
    content: {
      enabled: 'Show Vore FX',
      disabled: 'Do Not Show Vore FX',
    },
  },
  digest_leave_remains: {
    action: 'toggle_leaveremains',
    category: Category.Prey,
    tooltip: {
      main: '',
      enable:
        'Regardless of Predator Setting, you will not leave remains behind.' +
        ' Click this to allow leaving remains.',
      disable:
        'Your Predator must have this setting enabled in their belly modes to allow remains to show up,' +
        ' if they do not, they will not leave your remains behind, even with this on. Click to disable remains.',
    },
    content: {
      enabled: 'Allow Leaving Remains',
      disabled: 'Do Not Allow Leaving Remains',
    },
  },
  pickup_mechanics_active: {
    action: 'toggle_pickuppref',
    category: Category.Other,
    tooltip: {
      main: '',
      enable:
        'You will not participate in pick-up mechanics.' +
        ' Click this to allow picking up/being picked up.',
      disable:
        'Allows macros to pick you up into their hands, and you to pick up micros.' +
        ' Click to disable pick-up mechanics.',
    },
    content: {
      enabled: 'Pick-up Mechanics Enabled',
      disabled: 'Pick-up Mechanics Disabled',
    },
  },
  allow_spontaneous_tf: {
    action: 'toggle_allow_spontaneous_tf',
    category: Category.Other,
    tooltip: {
      main:
        'This toggle is for spontaneous or environment related transformation' +
        ' as a victim, such as via chemicals.',
      enable: 'Click here to allow being spontaneously transformed.',
      disable: 'Click here to disable being spontaneously transformed.',
    },
    content: {
      enabled: 'Spontaneous TF Enabled',
      disabled: 'Spontaneous TF Disabled',
    },
  },
  allow_mind_transfer: {
    action: 'toggle_allow_mind_transfer',
    category: Category.Other,
    tooltip: {
      main:
        'This toggle is for mind transfer interactions' +
        ' as a victim, such as mind-binder or dominate pred/prey.',
      enable: 'Click here to allow your mind being taken or swapped.',
      disable: 'Click here to disallow having your mind taken or swapped.',
    },
    content: {
      enabled: 'Mind Transfer Enabled',
      disabled: 'Mind Transfer Disabled',
    },
  },
  strip_mechanics_active: {
    action: 'toggle_strippref',
    category: Category.Prey,
    tooltip: {
      main: '',
      enable:
        'Regardless of Predator Setting, you will not be stripped inside their bellies.' +
        ' Click this to allow stripping.',
      disable:
        'Your Predator must have this setting enabled in their belly modes to allow stripping your gear,' +
        ' if they do not, they will not strip your gear, even with this on. Click to disable stripping.',
    },
    content: {
      enabled: 'Allow Worn Item Stripping',
      disabled: 'Do Not Allow Worn Item Stripping',
    },
  },
  contaminate_worn_items: {
    action: 'toggle_contaminate_pref',
    category: Category.Prey,
    tooltip: {
      main: '',
      enable:
        'Regardless of Predator Setting, items worn by you will not be digested/contaminated inside their bellies.' +
        ' Click this to allow worn item digestion/contamination.',
      disable:
        'Your Predator must have this setting enabled in their belly modes to allow contaminating/digesting your worn gear,' +
        ' if they do not, they will not contaminate/digest your gear, even with this on. Click to disable contamination/digestion.',
    },
    content: {
      enabled: 'Allow Worn Item Digestion/Contamination',
      disabled: 'Do Not Allow Worn Item Digestion/Contamination',
    },
  },
  eating_privacy_global: {
    action: 'toggle_global_privacy',
    category: Category.Pred,
    tooltip: {
      main:
        'Sets default belly behaviour for vorebellies for announcing' +
        ' ingesting or expelling prey' +
        ' Overwritten by belly-specific preferences if set.',
      enable: ' Click here to turn your messages subtle',
      disable: ' Click here to turn your  messages loud',
    },
    content: {
      enabled: 'Global Vore Privacy: Subtle',
      disabled: 'Global Vore Privacy: Loud',
    },
  },
  vore_death_privacy: {
    action: 'toggle_death_privacy',
    category: Category.Prey,
    tooltip: {
      main: 'Sets whether your vore deaths are announced to ghosts',
      enable: ' Click here to prevent announcing vore deaths',
      disable: ' Click here to allow announcing vore deaths',
    },
    content: {
      enabled: 'Vore Death Privacy: Unannonced',
      disabled: 'Vore Death Privacy: Announced',
    },
  },
  allow_mimicry: {
    action: 'toggle_mimicry',
    category: Category.Other,
    tooltip: {
      main: 'Allows some creatures to mimick your apperance.',
      enable: ' Click here to allow mimicry.',
      disable: ' Click here to forbid mimicry.',
    },
    content: {
      enabled: 'Allow Mimicry: Yes',
      disabled: 'Allow Mimicry: No',
    },
  },
  autotransferable: {
    action: 'toggle_autotransferable',
    category: Category.Prey,
    tooltip: {
      main: 'This button is for allowing or preventing belly auto-transfer mechanics from moving you.',
      enable: 'Click here to allow autotransfer.',
      disable: 'Click here to prevent autotransfer.',
    },
    content: {
      enabled: 'Auto-Transfer Allowed',
      disabled: 'Do Not Allow Auto-Transfer',
    },
  },
  liq_rec: {
    action: 'toggle_liq_rec',
    category: Category.Prey,
    tooltip: {
      main: 'This button is for allowing or preventing others from giving you liquids from their vore organs.',
      enable: 'Click here to allow receiving liquids.',
      disable: 'Click here to prevent receiving liquids.',
    },
    content: {
      enabled: 'Receiving Liquids Allowed',
      disabled: 'Do Not Allow Receiving Liquids',
    },
  },
  liq_giv: {
    action: 'toggle_liq_giv',
    category: Category.Pred,
    tooltip: {
      main: 'This button is for allowing or preventing others from taking liquids from your vore organs.',
      enable: 'Click here to allow taking liquids.',
      disable: 'Click here to prevent taking liquids.',
    },
    content: {
      enabled: 'Taking Liquids Allowed',
      disabled: 'Do Not Allow Taking Liquids',
    },
  },
  liq_apply: {
    action: 'toggle_liq_apply',
    category: Category.Prey,
    tooltip: {
      main: 'This button is for allowing or preventing vorgans from applying liquids to you.',
      enable: 'Click here to allow the application of liquids.',
      disable: 'Click here to prevent the application of liquids.',
    },
    content: {
      enabled: 'Applying Liquids Allowed',
      disabled: 'Do Not Allow Applying Liquids',
    },
  },
  soulcatcher_allow_capture: {
    action: 'toggle_soulcatcher_allow_capture',
    category: Category.Prey,
    tooltip: {
      main: 'This button is for allowing or preventing vorgans from soulcatching you.',
      enable: 'Click here to allow soul capturing.',
      disable: 'Click here to prevent soul capturing.',
    },
    content: {
      enabled: 'Soul Capturing Allowed',
      disabled: 'Do Not Allow Soul Capturing',
    },
  },
  soulcatcher_allow_takeover: {
    action: 'toggle_soulcatcher_allow_takeover',
    category: Category.Both,
    tooltip: {
      main: 'This button is for allowing or preventing to give body control to captured souls.',
      enable:
        'Click here to allow body takeovers. (Both parties need it enabled to function)',
      disable: 'Click here to prevent body takeovers.',
    },
    content: {
      enabled: 'Body Takeover Allowed',
      disabled: 'Do Not Allow Body Takeover',
    },
  },
  soulcatcher_allow_transfer: {
    action: 'toggle_soulcatcher_allow_transfer',
    category: Category.Prey,
    tooltip: {
      main: 'This button is for allowing or preventing soulcatchers from transferring your soul.',
      enable: 'Click here to allow soul transferring to sleevemates or mmis.',
      disable:
        'Click here to prevent soul transferring to sleevemates or mmis.',
    },
    content: {
      enabled: 'Soul Transfer Allowed',
      disabled: 'Do Not Allow Soul Transfer',
    },
  },
};

export const VorePreferences: VorePreferencesSection[] = [
  {
    heading: 'Preferences',
    id: 'prefsouter',
    children: [
      {
        heading: 'Vore',
        id: 'voreouter',
        children: [
          {
            heading: 'Prey & Pred Settings',
            id: 'vorepreypredsettings',
            content: Object.entries(PreferenceToggles)
              .filter(([_key, value]) => value.category === Category.Both)
              .map(([key, value]) => ({
                type: PrefType.Toggle,
                key,
                action: value.action,
                tooltip: value.tooltip,
                content: value.content,
              })),
          },
          {
            heading: 'Pred-only Settings',
            id: 'vorepredonlysettings',
            content: Object.entries(PreferenceToggles)
              .filter(([_key, value]) => value.category === Category.Pred)
              .map(([key, value]) => ({
                type: PrefType.Toggle,
                key,
                action: value.action,
                tooltip: value.tooltip,
                content: value.content,
              })),
          },
          {
            heading: 'Prey-only Settings',
            id: 'vorepreyonlysettings',
            content: Object.entries(PreferenceToggles)
              .filter(([_key, value]) => value.category === Category.Prey)
              .map(([key, value]) => ({
                type: PrefType.Toggle,
                key,
                action: value.action,
                tooltip: value.tooltip,
                content: value.content,
              })),
          },
          {
            heading: 'Other Settings',
            id: 'voreothersettings',
            content: Object.entries(PreferenceToggles)
              .filter(([_key, value]) => value.category === Category.Other)
              .map(([key, value]) => ({
                type: PrefType.Toggle,
                key,
                action: value.action,
                tooltip: value.tooltip,
                content: value.content,
              })),
          },
        ],
      },
    ],
  },
];

const flatten = (
  sections: VorePreferencesSection[],
  level: number = 0,
): (VorePreferencesSection & { level: number })[] => {
  return sections.flatMap(({ id, heading, content, children = [] }) => [
    { id, heading, content, level },
    ...flatten(children, level + 1),
  ]);
};

export const VorePreferencesFlat = flatten(VorePreferences);
