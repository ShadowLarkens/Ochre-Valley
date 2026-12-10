import { resolveLocationToEOL } from './helpers.ts';
import { type DMLSPClient, type DMObject, startDmLSP } from './langclient.ts';
import { REPO_ROOT } from './misc.ts';
import { generateVorePanel } from './modules/vore_panel.ts';

/**
 * flat traversal of all children
 */
const getChildrenRecursive = (object: DMObject): DMObject[] => {
  let array = [object];
  for (const child of object.children) {
    array = array.concat(getChildrenRecursive(child));
  }
  return array;
};

/**
 * Gets the object tree recursively starting at path
 * but then flattens it into a list instead of a tree
 */
const flatObjectTree = async (
  client: DMLSPClient,
  path: string,
): Promise<DMObject[]> => {
  const object = await client.queryObjectTreeRecursive(path);
  return getChildrenRecursive(object);
};

/**
 * Traverses the tree upwards to find a variable value
 * @returns the value or null if it wasn't found
 */
const getVariableValue = async (
  objtree: DMObject[],
  target: DMObject,
  variable: string,
) => {
  const v = target.vars.find((v) => v.name === variable);
  if (v) {
    let value = await resolveLocationToEOL(v.location);
    const no_eq = /^\s*=\s*(.*)/.exec(value);
    if (no_eq) {
      value = no_eq[1]!.trim();
    }
    return value;
  }

  const parentName = target.name.substring(0, target.name.lastIndexOf('/'));
  const parent = objtree.find((v) => v.name === parentName);
  if (!parent) {
    return null;
  }

  return getVariableValue(objtree, parent, variable);
};

/**
 * The magic happens here!~ ✨ <- not AI btw I just wanted to shitpost
 */
async function main() {
  console.log('Operating on repo', REPO_ROOT);

  const dmLSP = await startDmLSP();
  if (!dmLSP) {
    console.error('Unable to start LSP.');
    process.exit(1);
  }

  const { child, client } = dmLSP;
  // tell it we're ready or it'll never answer our calls
  client.notify('initialized', {});

  // Actual meat of the program
  console.log('Generating types for vore panel...');
  await generateVorePanel(client);

  // Destroy The Child
  child.kill();
  process.exit(0);
}

try {
  main();
} catch (e) {
  console.error(e);
  process.exit(1);
}
