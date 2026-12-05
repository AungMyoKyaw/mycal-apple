import fs from 'node:fs';
import path from 'node:path';

const repoRoot = path.resolve(import.meta.dirname, '..');
const screenshotsDir = path.join(repoRoot, 'screenshots');
const outCommandsPath = path.join(repoRoot, 'design', 'appstore_commands.json');

const cmds = [];
let nextId = 2; // Page 1 is id=1

function renamePage(name) {
  cmds.push({ command: 'page.rename', params: { name } });
}

function setPageBg(color) {
  cmds.push({ command: 'page.setBackground', params: { color } });
}

function frame(name, x, y, w, h, props = {}, parent = undefined) {
  const id = nextId++;
  const params = { type: 'frame', name, x, y, width: w, height: h, props: { clip: true, ...props } };
  if (parent !== undefined) params.parent = parent;
  cmds.push({ command: 'node.create', params });
  return id;
}

function rect(parent, name, x, y, w, h, props = {}) {
  const id = nextId++;
  cmds.push({
    command: 'node.create',
    params: { type: 'rectangle', name, parent, x, y, width: w, height: h, props },
  });
  return id;
}

function text(parent, name, x, y, w, h, content, props = {}) {
  const id = nextId++;
  cmds.push({
    command: 'node.create',
    params: { type: 'text', name, parent, x, y, width: w, height: h, text: content, props },
  });
  return id;
}

function placeImage(parent, name, filePath, x, y, w, h, mode = 'fill') {
  const id = nextId++;
  cmds.push({
    command: 'image.place',
    params: { path: filePath, parent, name, x, y, width: w, height: h, mode },
  });
  return id;
}

function badgePill(parent, x, y, w = 460, h = 72, fontSize = 23) {
  rect(parent, 'BadgeBg', x, y, w, h, {
    fill: '#FCECEB',
    cornerRadius: Math.round(h / 2),
    stroke: '#F2C6C3',
    strokeWeight: 1.5,
  });
  const textH = Math.round(fontSize * 1.6);
  const textY = y + Math.round((h - textH) / 2);
  text(parent, 'BadgeText', x + 16, textY, w - 32, textH, 'MyCal · မြန်မာပြက္ခဒိန်', {
    fontFamily: 'Noto Sans Myanmar',
    fontSize,
    fontStyle: 'SemiBold',
    lineHeight: textH,
    fill: '#D93025',
    textAlign: 'center',
  });
}

renamePage('App Store Screenshots');
setPageBg('#E9E5DC');

// 1. iPhone (1290 x 2796) — ios-iphone.png is 1206 x 2622 (ratio 0.45995)
{
  const root = frame('appstore-iphone', 0, 0, 1290, 2796, {
    fill: '#F7F5F0',
  });

  badgePill(root, 88, 108, 460, 72, 23);

  text(root, 'Headline', 88, 212, 1114, 210, 'Myanmar Calendar.\nNative & Fast.', {
    fontFamily: 'Helvetica Neue',
    fontSize: 88,
    fontStyle: 'Bold',
    lineHeight: 98,
    fill: '#1D1D1F',
  });
  text(root, 'Subtitle', 88, 434, 1080, 96, 'Lunar phases, Sabbath days, Public Holidays\n& Apple Calendar in one clean view.', {
    fontFamily: 'Helvetica Neue',
    fontSize: 34,
    fontStyle: 'Regular',
    lineHeight: 46,
    fill: '#636366',
  });

  rect(root, 'DeviceShadow', 161, 628, 968, 2106, {
    fill: '#1D1D1F',
    opacity: 0.08,
    cornerRadius: 84,
  });

  // 960 x 2088 screen + 24px bezel = 1008 x 2136 centered at x=141
  const bezel = frame('iPhoneFrame', 141, 604, 1008, 2136, {
    fill: '#18181B',
    cornerRadius: 84,
    stroke: '#3A3A40',
    strokeWeight: 4,
  }, root);

  const screen = frame('iPhoneScreen', 24, 24, 960, 2088, {
    fill: '#FFFFFF',
    cornerRadius: 64,
  }, bezel);

  placeImage(
    screen,
    'iPhoneScreenshot',
    path.join(screenshotsDir, 'ios-iphone.png'),
    0,
    0,
    960,
    2088,
    'fill'
  );
}

// 2. iPad (2064 x 2752) — ipados-ipad.png is 2064 x 2752 (exact 3:4)
{
  const root = frame('appstore-ipad', 1500, 0, 2064, 2752, {
    fill: '#F7F5F0',
  });

  badgePill(root, 120, 100, 460, 72, 23);

  text(root, 'Headline', 120, 198, 1824, 110, 'Designed for iPad.', {
    fontFamily: 'Helvetica Neue',
    fontSize: 92,
    fontStyle: 'Bold',
    lineHeight: 102,
    fill: '#1D1D1F',
  });
  text(root, 'Subtitle', 120, 318, 1600, 56, 'Full month grid, Baydin summary, Almanac & Apple Calendar sync.', {
    fontFamily: 'Helvetica Neue',
    fontSize: 36,
    fontStyle: 'Regular',
    lineHeight: 46,
    fill: '#636366',
  });

  rect(root, 'DeviceShadow', 202, 468, 1660, 2224, {
    fill: '#1D1D1F',
    opacity: 0.08,
    cornerRadius: 56,
  });

  // 1644 x 2192 screen (exact 3:4) + 28px bezel = 1700 x 2248 centered at x=182
  const bezel = frame('iPadFrame', 182, 444, 1700, 2248, {
    fill: '#18181B',
    cornerRadius: 56,
    stroke: '#3A3A40',
    strokeWeight: 4,
  }, root);

  const screen = frame('iPadScreen', 28, 28, 1644, 2192, {
    fill: '#FFFFFF',
    cornerRadius: 34,
  }, bezel);

  placeImage(
    screen,
    'iPadScreenshot',
    path.join(screenshotsDir, 'ipados-ipad.png'),
    0,
    0,
    1644,
    2192,
    'fill'
  );
}

// 3. macOS (2560 x 1600) — macos.png is 2560 x 1640 (ratio 1.56098)
{
  const root = frame('appstore-macos', 3800, 0, 2560, 1600, {
    fill: '#F7F5F0',
  });

  badgePill(root, 120, 68, 450, 66, 21);

  text(root, 'Headline', 120, 152, 1200, 90, 'Native for macOS.', {
    fontFamily: 'Helvetica Neue',
    fontSize: 74,
    fontStyle: 'Bold',
    lineHeight: 84,
    fill: '#1D1D1F',
  });
  text(root, 'Subtitle', 1320, 172, 1120, 60, 'Menu bar popover, Day Inspector, Baydin & Print/ICS export.', {
    fontFamily: 'Helvetica Neue',
    fontSize: 30,
    fontStyle: 'Regular',
    lineHeight: 40,
    fill: '#636366',
    textAlign: 'right',
  });

  rect(root, 'WindowShadow', 308, 294, 1944, 1258, {
    fill: '#1D1D1F',
    opacity: 0.1,
    cornerRadius: 28,
  });

  // Exact 2560:1640 ratio at 1984 x 1271 centered at x=288
  const win = frame('MacWindowFrame', 288, 274, 1984, 1271, {
    fill: '#FFFFFF',
    cornerRadius: 24,
    stroke: '#D0CEC7',
    strokeWeight: 2,
  }, root);

  placeImage(
    win,
    'MacOSScreenshot',
    path.join(screenshotsDir, 'macos.png'),
    0,
    0,
    1984,
    1271,
    'fill'
  );
}

// 4. watchOS (416 x 496)
{
  const root = frame('appstore-watch', 6600, 0, 416, 496, {
    fill: '#000000',
  });

  placeImage(
    root,
    'WatchOSScreenshot',
    path.join(screenshotsDir, 'watchos-watch.png'),
    0,
    0,
    416,
    496,
    'fill'
  );
}

fs.writeFileSync(outCommandsPath, JSON.stringify(cmds, null, 2));
console.log(`Wrote ${cmds.length} commands to ${outCommandsPath}`);
