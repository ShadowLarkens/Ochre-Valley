//! This file has all of OV's specific build stuff, exports are referenced in main
import Juke from './juke/index.js';
import { bunRoot, bunWithCwd } from './lib/bun';

// OV Edit Tag Check
export const bunOvEdit = bunWithCwd('./tools/ov_edit_check');

export const OvBunTarget = new Juke.Target({
  inputs: ['tools/ov_edit_check/package.json'],
  executes: () => {
    return bunOvEdit('install', '--frozen-lockfile', '--ignore-scripts');
  },
});

export const OvEditLintTarget = new Juke.Target({
  dependsOn: [OvBunTarget],
  executes: () => {
    return bunRoot('run', './tools/ov_edit_check/index.ts');
  },
});

// Default Branch
export const OvLintTarget = new Juke.Target({
  dependsOn: [OvEditLintTarget],
});

// Type bridge
export const bunDmTguiTypeBridge = bunWithCwd('./tools/dm_tgui_type_bridge');

export const OvDmTguiTypeBridgeBun = new Juke.Target({
  inputs: ['tools/dm_tgui_type_bridge/package.json'],
  executes: () => {
    return bunDmTguiTypeBridge(
      'install',
      '--frozen-lockfile',
      '--ignore-scripts',
    );
  },
});

export const OvDmTguiTypeBridgeTarget = new Juke.Target({
  dependsOn: [OvDmTguiTypeBridgeBun],
  // If you put your prefs outside of this you're SOL
  // Instructions for downstream: Include your modular folder here
  inputs: [
    'modular_causticcove/code/modules/vore/eating/vorepanel2/**',
    'tools/dm_tgui_type_bridge/**/*.ts',
  ],
  outputs: ['tgui/packages/common/vore_panel_bindings.ts'],
  executes: () => {
    return bunDmTguiTypeBridge('run generate');
  },
});

export const OvDmTguiTypeBridgeFormatTarget = new Juke.Target({
  dependsOn: [OvDmTguiTypeBridgeTarget],
  inputs: ['tgui/packages/common/vore_panel_bindings.ts'],
  outputs: [],
  executes: () => {
    return bunRoot(
      'biome format --fix tgui/packages/common/vore_panel_bindings.ts',
    );
  },
});
