import { cp, mkdir, copyFile, access } from 'node:fs/promises';

const root = new URL('../', import.meta.url);
const output = new URL('../dist/', import.meta.url);
await mkdir(output, { recursive: true });

for (const file of ['index.html', 'manifest.webmanifest', 'sw.js']) {
  await access(new URL(file, root));
  await copyFile(new URL(file, root), new URL(file, output));
}

await cp(new URL('assets/', root), new URL('assets/', output), { recursive: true });

console.log('KADER web assets prepared in dist/.');
