import path from 'node:path';
import ansis from 'ansis';
import type { DMLSPClient, Proc } from '../langclient.ts';
import { REPO_ROOT } from '../misc.ts';

type DataProc = {
  name: string;
  prefix: string;
  schemas: { key: string; schema: string }[];
  // savefile_key: string;
  // savefile_identifier: SavefileIdentifier;
  // zod_schema: string;
  // zod_schema_constant?: string;
};

const reportError = (proc: Proc, message: string) => {
  console.error(
    `${ansis.bold('ERROR: ')} Parsing ${proc.name} \
(${proc.location.uri}:${proc.location.range.start.line}) failed: ${message}`,
  );
};

const getDataProcs = async (client: DMLSPClient): Promise<DataProc[]> => {
  const request = await client.queryObjectTree('/datum/vore_panel');

  const procs = [];

  for (const proc of request.procs) {
    if (proc.name.startsWith('handle_data_request')) {
      const body = proc.source;
      const lines = body.split('\n').map((x) => x.trim());

      let prefix = null;
      const schemas = [];

      for (const line of lines) {
        // Found a directive comment
        if (line.startsWith('//#')) {
          const directive_parts = line.split(' ');
          if (directive_parts[0] === '//#') {
            if (directive_parts.length < 2) {
              reportError(
                proc,
                `${directive_parts} did not have enough arguments.`,
              );
              continue;
            }

            switch (directive_parts[1]) {
              case 'PREFIX':
                prefix = directive_parts[2] || '';
                break;
              case 'SCHEMA': {
                if (directive_parts.length < 4) {
                  reportError(
                    proc,
                    `${directive_parts} did not have enough arguments for SCHEMA.`,
                  );
                  break;
                }

                const key = directive_parts[2]!;
                const schema = line.substring(line.indexOf(key) + key.length);

                schemas.push({ key, schema });
                break;
              }
              default:
                reportError(
                  proc,
                  `Unable to identify directive "${directive_parts[1]}"`,
                );
                break;
            }
          }
        }
      }

      if (prefix === null || !schemas.length) {
        // No error, we just skip this one.
        continue;
      }

      procs.push({
        name: proc.name,
        prefix,
        schemas,
      });
    }
  }

  return procs;
};

const generateTypescript = async (procs: DataProc[]) => {
  const globalFile = Bun.file(
    path.resolve(__dirname, '../templates/global.ts'),
  );
  const voreFile = Bun.file(path.resolve(__dirname, '../templates/vore.ts'));

  let template = await globalFile.text();
  template += await voreFile.text();

  let code = '';

  // Generate the primary schema
  code += 'export const VorePanelDataSchema = {';
  for (const proc of procs) {
    for (const schema of proc.schemas) {
      code += `"${proc.prefix}.${schema.key}": z.object({ "${schema.key}": (${schema.schema})}),`;
    }
  }
  code += '}';

  return template.replace('/*GENERATED*/', code);
};
//   // Write template result document
//
// };

const BINDINGS_FILE = path.resolve(
  REPO_ROOT,
  'tgui',
  'packages',
  'common',
  'vore_panel_bindings.ts',
);

export const generateVorePanel = async (client: DMLSPClient) => {
  const dataProcs = await getDataProcs(client);
  const code = await generateTypescript(dataProcs);
  await Bun.write(BINDINGS_FILE, code);
  console.log(
    'Generated',
    code.length,
    'bytes of bindings for the vore panel at',
    BINDINGS_FILE,
  );
  const bindings_url = `file://${path.resolve(BINDINGS_FILE, '..')}`;
  console.log(
    `${ansis.greenBright.link(bindings_url, '-View generated bindings-')}`,
  );
};
