import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";

const manifestPath = join("android", "app", "src", "main", "AndroidManifest.xml");
const manifest = await readFile(manifestPath, "utf8");

if (!manifest.includes("<manifest") || !manifest.includes("<application")) {
  throw new Error("Unexpected AndroidManifest.xml structure; refusing to modify it.");
}

let updated = manifest;

if (!updated.includes('android:name="android.hardware.touchscreen"')) {
  updated = updated.replace(
    /(<application\b)/,
    '    <uses-feature android:name="android.hardware.touchscreen" android:required="false" />\n\n    $1'
  );
}

if (!updated.includes('android:banner="@drawable/tv_banner"')) {
  updated = updated.replace(
    /<application\b/,
    '<application android:banner="@drawable/tv_banner"'
  );
}

if (!updated.includes("android.intent.category.LEANBACK_LAUNCHER")) {
  const launcherFilter = /(<intent-filter>[\s\S]*?<action android:name="android\.intent\.action\.MAIN"\s*\/>[\s\S]*?<category android:name="android\.intent\.category\.LAUNCHER"\s*\/>)([\s\S]*?<\/intent-filter>)/;
  if (!launcherFilter.test(updated)) {
    throw new Error("Could not find the MAIN/LAUNCHER intent filter.");
  }
  updated = updated.replace(
    launcherFilter,
    '$1\n                <category android:name="android.intent.category.LEANBACK_LAUNCHER" />$2'
  );
}

await writeFile(manifestPath, updated, "utf8");

const drawablePath = join("android", "app", "src", "main", "res", "drawable", "tv_banner.xml");
await mkdir(dirname(drawablePath), { recursive: true });
const drawable = [
  '<?xml version="1.0" encoding="utf-8"?>',
  '<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">',
  '    <corners android:radius="8dp" />',
  '    <gradient android:startColor="#090909" android:centerColor="#191919" android:endColor="#090909" android:angle="0" />',
  '    <stroke android:width="2dp" android:color="#D8B45A" />',
  '</shape>',
  ''
].join("\n");
await writeFile(drawablePath, drawable, "utf8");

console.log("Android TV launcher metadata and KADER banner configured.");
