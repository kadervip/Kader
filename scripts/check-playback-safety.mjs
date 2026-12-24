import { readFileSync } from 'node:fs';

const html = readFileSync(new URL('../index.html', import.meta.url), 'utf8');
const failures = [];

if (/poster_url\s*,\s*video_url/.test(html)) {
  failures.push('Catalog query still selects the legacy video_url field.');
}
const helper = html.match(/function getVideoUrl\(movie\)\s*\{([\s\S]*?)\n\}/);
if (!helper || !/return\s+''\s*;/.test(helper[1])) {
  failures.push('getVideoUrl must fail closed and return an empty source.');
}
if (!html.includes("db.rpc('kader_can_access_movie'")) {
  failures.push('Playback authorization RPC is missing.');
}
if (!html.includes('createSignedUrl(storagePath,300)')) {
  failures.push('Private storage signed URL flow is missing or expiry changed unexpectedly.');
}
if (failures.length) {
  console.error(failures.join('\n'));
  process.exit(1);
}
console.log('KADER playback static safety checks passed.');
