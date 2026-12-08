import { cp, mkdir, copyFile, access, readFile } from 'node:fs/promises';
import { Script } from 'node:vm';

const root = new URL('../', import.meta.url);
const output = new URL('../dist/', import.meta.url);
await mkdir(output, { recursive: true });

const html = await readFile(new URL('index.html', root), 'utf8');
const inlineScripts = [...html.matchAll(/<script\\b[^>]*>([\\s\\S]*?)<\\/script>/gi)]
  .map(match => match[1])
  .filter(source => source.trim());

for (let index = 0; index < inlineScripts.length; index += 1) {
  try {
    new Script(inlineScripts[index], { filename: `index.html:inline-script-${index + 1}` });
  } catch (error) {
    throw new Error(`KADER JavaScript syntax check failed in inline script ${index + 1}: ${error.message}`);
  }
}

console.log(`Validated ${inlineScripts.length} inline JavaScript block(s).`);

for (const file of ['index.html', 'manifest.webmanifest', 'sw.js']) {
  await access(new URL(file, root));
  await copyFile(new URL(file, root), new URL(file, output));
}

await cp(new URL('assets/', root), new URL('assets/', output), { recursive: true });

console.log('KADER web assets prepared in dist/.');
