import fs from 'node:fs';
import path from 'node:path';

const cmds = [];
let nextId = 2; // Page 1 is id=1

function renamePage(name) {
  cmds.push({ command: 'page.rename', params: { name } });
}
function setPageBg(color) {
  cmds.push({ command: 'page.setBackground', params: { color } });
}
function addPage(name, bg = '#0A0B0E') {
  const id = nextId++;
  cmds.push({ command: 'page.add', params: { name } });
  cmds.push({ command: 'page.setBackground', params: { color: bg } });
  return id;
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
  cmds.push({ command: 'node.create', params: { type: 'rectangle', name, parent, x, y, width: w, height: h, props } });
  return id;
}
function ellipse(parent, name, x, y, w, h, props = {}) {
  const id = nextId++;
  cmds.push({ command: 'node.create', params: { type: 'ellipse', name, parent, x, y, width: w, height: h, props } });
  return id;
}
function line(parent, name, x, y, w, color, weight = 1) {
  const id = nextId++;
  cmds.push({ command: 'node.create', params: { type: 'rectangle', name, parent, x, y, width: w, height: weight, props: { fill: color } } });
  return id;
}
function vec(parent, name, x, y, w, h, svgPath, props = {}) {
  const id = nextId++;
  cmds.push({ command: 'node.create', params: { type: 'vector', name, parent, x, y, width: w, height: h, path: svgPath, props } });
  return id;
}
function text(parent, name, str, x, y, w, h, props = {}) {
  const id = nextId++;
  const isBurmese = /[\u1000-\u109F]/.test(str);
  const defaults = {
    fontFamily: isBurmese ? 'Noto Sans Myanmar' : 'Helvetica Neue',
    fontSize: 13,
    lineHeight: isBurmese ? '150%' : '130%',
    textAutoResize: 'none',
    fill: '#F5F6F8',
    textAlign: 'left',
  };
  cmds.push({
    command: 'node.create',
    params: { type: 'text', name, parent, x, y, width: w, height: h, text: str, props: { ...defaults, ...props } }
  });
  return id;
}

// Color Palettes
const THEME = {
  dark: {
    canvas: '#0E0F12',
    surface: '#17191F',
    elevated: '#20232B',
    subtle: '#262A34',
    border: '#2E3340',
    text: '#F5F6F8',
    text2: '#A1A6B5',
    text3: '#6E7385',
    gold: '#F2C94C',
    goldSoft: '#2C2514',
    vermilion: '#FF5A4E',
    vermilionSoft: '#2E1818',
    indigo: '#818CF8',
    indigoSoft: '#1D1F33',
    teal: '#2DD4BF',
    tealSoft: '#132A29',
    glass: '#1E2129',
    glassStroke: '#383E4F',
  },
  light: {
    canvas: '#F5F5F7',
    surface: '#FFFFFF',
    elevated: '#FFFFFF',
    subtle: '#EBEBF0',
    border: '#D8D8DF',
    text: '#111216',
    text2: '#5A5D68',
    text3: '#8A8E9B',
    gold: '#B8860B',
    goldSoft: '#FDF6E3',
    vermilion: '#D93829',
    vermilionSoft: '#FDECEB',
    indigo: '#4F46E5',
    indigoSoft: '#EEF2FF',
    teal: '#0D9488',
    tealSoft: '#E6F7F5',
    glass: '#FFFFFF',
    glassStroke: '#D5D7E0',
  }
};

// Lucide-style crisp vector icon paths (24x24 viewBox)
const ICONS = {
  calendar: 'M8 2v4M16 2v4M3 10h18M5 4h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2Z',
  sun: 'M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8Z',
  sparkles: 'M12 3l1.9 5.1L19 10l-5.1 1.9L12 17l-1.9-5.1L5 10l5.1-1.9L12 3Z',
  settings: 'M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8ZM3 12h2M19 12h2M12 3v2M12 19v2',
  plus: 'M12 5v14M5 12h14',
  chevronLeft: 'M15 18l-6-6 6-6',
  chevronRight: 'M9 18l6-6-6-6',
  bell: 'M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.94 1.94 0 0 0 3.4 0',
  sidebar: 'M3 5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5ZM15 3v18',
  swap: 'M8 3L4 7l4 4M4 7h16M16 21l4-4-4-4M20 17H4',
};

function drawIcon(parent, name, iconKey, x, y, size, color, strokeWeight = 1.8) {
  vec(parent, name, x, y, size, size, ICONS[iconKey], {
    fill: 'none',
    stroke: color,
    strokeWeight,
    strokeCap: 'round',
    strokeJoin: 'round',
  });
}

// Custom Geometric Moon Phase Discs
function drawMoon(parent, phase, x, y, size, t) {
  if (phase === 'full') {
    ellipse(parent, 'Moon Halo', x - 3, y - 3, size + 6, size + 6, { fill: t.gold, opacity: 0.22 });
    ellipse(parent, 'Full Moon', x, y, size, size, { fill: t.gold });
  } else if (phase === 'new') {
    ellipse(parent, 'New Moon Ring', x, y, size, size, { fill: t.indigoSoft, stroke: t.indigo, strokeWeight: 2 });
  } else if (phase === 'waxing') {
    ellipse(parent, 'Moon Base', x, y, size, size, { fill: t.subtle, stroke: t.border, strokeWeight: 1 });
    ellipse(parent, 'Waxing Lit', x + size * 0.28, y + 1, size * 0.7, size - 2, { fill: t.gold, opacity: 0.85 });
  } else {
    // waning
    ellipse(parent, 'Moon Base', x, y, size, size, { fill: t.subtle, stroke: t.border, strokeWeight: 1 });
    ellipse(parent, 'Waning Lit', x + 1, y + 1, size * 0.65, size - 2, { fill: t.gold, opacity: 0.85 });
  }
}

function pill(parent, label, x, y, w, h, bg, fg, fontSize = 11) {
  rect(parent, 'Pill BG ' + label, x, y, w, h, { fill: bg, cornerRadius: h / 2 });
  text(parent, 'Pill Text ' + label, label, x + 8, y + Math.floor((h - fontSize * 1.45) / 2), w - 16, h, {
    fontSize,
    fontStyle: 'Medium',
    fill: fg,
    textAlign: 'center',
  });
}

// Real November 2026 Calendar Data from projects/life/mycal (Nov 1, 2026 = Sunday)
const NOV_2026 = [
  { g: 1, my: 'ဆုတ် ၉', full: 'သီတင်းကျွတ် လပြည့်ကျော် ၉', phase: 'waning' },
  { g: 2, my: 'ဆုတ် ၁၀', phase: 'waning', events: 1 },
  { g: 3, my: 'ဆုတ် ၁၁', phase: 'waning' },
  { g: 4, my: 'ဆုတ် ၁၂', phase: 'waning', events: 2 },
  { g: 5, my: 'ဆုတ် ၁၃', phase: 'waning', sabbathEve: true },
  { g: 6, my: 'လကွယ်', phase: 'new', sabbath: true },
  { g: 7, my: 'တန်ဆောင် ၁', phase: 'waxing' },
  { g: 8, my: 'ဆန်း ၂', phase: 'waxing' },
  { g: 9, my: 'ဆန်း ၃', phase: 'waxing', events: 1 },
  { g: 10, my: 'ဆန်း ၄', phase: 'waxing' },
  { g: 11, my: 'ဆန်း ၅', phase: 'waxing' },
  { g: 12, my: 'ဆန်း ၆', phase: 'waxing', events: 1 },
  { g: 13, my: 'ဆန်း ၇', phase: 'waxing', sabbathEve: true },
  { g: 14, my: 'ဆန်း ၈', phase: 'waxing', sabbath: true },
  { g: 15, my: 'ဆန်း ၉', phase: 'waxing' },
  { g: 16, my: 'ဆန်း ၁၀', phase: 'waxing' },
  { g: 17, my: 'ဆန်း ၁၁', phase: 'waxing', events: 2 },
  { g: 18, my: 'ဆန်း ၁၂', phase: 'waxing' },
  { g: 19, my: 'ဆန်း ၁၃', phase: 'waxing' },
  { g: 20, my: 'ဆန်း ၁၄', phase: 'waxing', sabbathEve: true },
  { g: 21, my: 'လပြည့်', phase: 'full', sabbath: true, holiday: 'တန်ဆောင်တိုင်' },
  { g: 22, my: 'ဆုတ် ၁', phase: 'waning' },
  { g: 23, my: 'ဆုတ် ၂', phase: 'waning', events: 1 },
  { g: 24, my: 'ဆုတ် ၃', phase: 'waning' },
  { g: 25, my: 'ဆုတ် ၄', phase: 'waning' },
  { g: 26, my: 'ဆုတ် ၅', phase: 'waning', events: 1 },
  { g: 27, my: 'ဆုတ် ၆', phase: 'waning', today: true, events: 2 },
  { g: 28, my: 'ဆုတ် ၇', phase: 'waning', sabbathEve: true },
  { g: 29, my: 'ဆုတ် ၈', phase: 'waning', sabbath: true },
  { g: 30, my: 'ဆုတ် ၉', phase: 'waning' },
];

// =========================================================================
// PAGE 1: 01 DESIGN SYSTEM
// =========================================================================
renamePage('01 Design System');
setPageBg('#08090C');

const ds = frame('Design System — Tokens, Typography & Components', 0, 0, 2100, 1280, {
  fill: '#0E0F12',
  cornerRadius: 24,
  stroke: '#262A34',
  strokeWeight: 1,
});

// Header
text(ds, 'DS Title', 'MyCal Design System', 60, 48, 600, 44, { fontSize: 32, fontStyle: 'Bold', fill: '#F5F6F8' });
text(ds, 'DS Subtitle', 'မြန်မာပြက္ခဒိန် · Modern Apple Native (Liquid Glass iOS 26 / macOS 26 + .ultraThinMaterial fallback for iOS 18 / macOS 15 / watchOS 11)', 60, 96, 1300, 32, {
  fontSize: 15, fill: '#A1A6B5'
});
pill(ds, 'v1.0 Master', 1860, 56, 160, 34, '#2C2514', '#F2C94C', 13);
line(ds, 'DS Divider', 60, 148, 1980, '#262A34', 1);

// Section 1: Color Tokens (Dark & Light)
text(ds, 'Sec Colors', '01 · COLOR TOKENS', 60, 176, 320, 24, { fontSize: 12, fontStyle: 'Bold', letterSpacing: '1.5', fill: '#818CF8' });

const swatchesDark = [
  ['Canvas', '#0E0F12', '#2E3340'],
  ['Surface', '#17191F', '#2E3340'],
  ['Elevated', '#20232B', '#383E4F'],
  ['Full Moon Gold', '#F2C94C', '#F2C94C'],
  ['Holiday Vermilion', '#FF5A4E', '#FF5A4E'],
  ['New Moon Indigo', '#818CF8', '#818CF8'],
  ['Sabbath Eve Teal', '#2DD4BF', '#2DD4BF'],
];
text(ds, 'Dark Label', 'Dark Mode (Default)', 60, 212, 240, 22, { fontSize: 14, fontStyle: 'Bold', fill: '#F5F6F8' });
swatchesDark.forEach(([label, hex, stroke], i) => {
  const sx = 60 + i * 136;
  rect(ds, 'SwD ' + label, sx, 244, 120, 72, { fill: hex, cornerRadius: 14, stroke, strokeWeight: 1 });
  text(ds, 'SwD Name ' + label, label, sx, 324, 120, 20, { fontSize: 11, fontStyle: 'Medium', fill: '#F5F6F8' });
  text(ds, 'SwD Hex ' + label, hex, sx, 344, 120, 18, { fontSize: 11, fill: '#6E7385' });
});

const swatchesLight = [
  ['Canvas', '#F5F5F7', '#D8D8DF'],
  ['Surface', '#FFFFFF', '#D8D8DF'],
  ['Subtle', '#EBEBF0', '#D8D8DF'],
  ['Full Moon Gold', '#B8860B', '#B8860B'],
  ['Holiday Vermilion', '#D93829', '#D93829'],
  ['New Moon Indigo', '#4F46E5', '#4F46E5'],
  ['Sabbath Eve Teal', '#0D9488', '#0D9488'],
];
text(ds, 'Light Label', 'Light Mode (Adaptive)', 1080, 212, 240, 22, { fontSize: 14, fontStyle: 'Bold', fill: '#F5F6F8' });
swatchesLight.forEach(([label, hex, stroke], i) => {
  const sx = 1080 + i * 136;
  rect(ds, 'SwL ' + label, sx, 244, 120, 72, { fill: hex, cornerRadius: 14, stroke, strokeWeight: 1 });
  text(ds, 'SwL Name ' + label, label, sx, 324, 120, 20, { fontSize: 11, fontStyle: 'Medium', fill: '#F5F6F8' });
  text(ds, 'SwL Hex ' + label, hex, sx, 344, 120, 18, { fontSize: 11, fill: '#6E7385' });
});

// Section 2: Typography Scale (SF Pro + Noto Sans Myanmar)
line(ds, 'DS Div2', 60, 392, 1980, '#262A34', 1);
text(ds, 'Sec Type', '02 · BILINGUAL TYPOGRAPHY (SF PRO + NOTO SANS MYANMAR · 1.5× SAFE LINE HEIGHT)', 60, 416, 800, 24, { fontSize: 12, fontStyle: 'Bold', letterSpacing: '1.5', fill: '#818CF8' });

rect(ds, 'Type Card', 60, 452, 960, 340, { fill: '#17191F', cornerRadius: 20, stroke: '#2E3340', strokeWeight: 1 });
text(ds, 'T1', 'Display · 28pt', 92, 482, 150, 24, { fontSize: 12, fill: '#6E7385' });
text(ds, 'T1 Ex', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆ ရက်', 250, 472, 740, 48, { fontSize: 26, fontStyle: 'Bold', fill: '#F5F6F8' });

text(ds, 'T2', 'Title · 20pt', 92, 548, 150, 24, { fontSize: 12, fill: '#6E7385' });
text(ds, 'T2 Ex', 'November 2026 · မြန်မာသက္ကရာဇ် ၁၃၈၈', 250, 540, 740, 38, { fontSize: 19, fontStyle: 'Bold', fill: '#F2C94C' });

text(ds, 'T3', 'Heading · 15pt', 92, 608, 150, 24, { fontSize: 12, fill: '#6E7385' });
text(ds, 'T3 Ex', 'သာသနာနှစ် ၂၅၇၀ · ဝါကြီးထပ်နှစ် (Big Watat)', 250, 602, 740, 32, { fontSize: 15, fontStyle: 'Medium', fill: '#F5F6F8' });

text(ds, 'T4', 'Body · 13pt', 92, 662, 150, 24, { fontSize: 12, fill: '#6E7385' });
text(ds, 'T4 Ex', 'မဟာဘုတ် · ရာဇာ   ·   ရက်ရာဇာ   ·   မြင်းနှစ် (Horse)   ·   ဓနုရာသီ', 250, 658, 740, 32, { fontSize: 13, fill: '#A1A6B5' });

text(ds, 'T5', 'Cell Micro · 10pt', 92, 718, 150, 24, { fontSize: 12, fill: '#6E7385' });
text(ds, 'T5 Ex', 'လဆန်း ၈ (ဥပုသ်)   ·   လပြည့် (တန်ဆောင်တိုင်)   ·   လကွယ်   ·   အဖိတ်', 250, 714, 740, 28, { fontSize: 11, fill: '#A1A6B5' });

// Section 3: Lunar Vector Set + Lucide/SF Icons
text(ds, 'Sec Icons', '03 · CUSTOM LUNAR VECTORS & ICONOGRAPHY (SF SYMBOLS ↔ LUCIDE)', 1060, 416, 900, 24, { fontSize: 12, fontStyle: 'Bold', letterSpacing: '1.5', fill: '#818CF8' });
rect(ds, 'Icon Card', 1060, 452, 980, 340, { fill: '#17191F', cornerRadius: 20, stroke: '#2E3340', strokeWeight: 1 });

const moons = [
  ['waxing', 'Waxing', 'လဆန်း'],
  ['full', 'Full Moon', 'လပြည့်'],
  ['waning', 'Waning', 'လပြည့်ကျော်'],
  ['new', 'New Moon', 'လကွယ်'],
];
moons.forEach(([p, en, my], i) => {
  const mx = 1104 + i * 224;
  rect(ds, 'MBox ' + p, mx, 484, 196, 128, { fill: '#20232B', cornerRadius: 16, stroke: '#2E3340', strokeWeight: 1 });
  drawMoon(ds, p, mx + 78, 504, 40, THEME.dark);
  text(ds, 'MEn ' + p, en, mx, 554, 196, 20, { fontSize: 13, fontStyle: 'Bold', textAlign: 'center', fill: '#F5F6F8' });
  text(ds, 'MMy ' + p, my, mx, 576, 196, 26, { fontSize: 12, textAlign: 'center', fill: '#A1A6B5' });
});

const iconList = ['calendar', 'sun', 'sparkles', 'swap', 'bell', 'plus', 'sidebar', 'settings'];
iconList.forEach((k, i) => {
  const ix = 1104 + i * 112;
  rect(ds, 'IBox ' + k, ix, 644, 92, 92, { fill: '#20232B', cornerRadius: 16, stroke: '#2E3340', strokeWeight: 1 });
  drawIcon(ds, 'Ic ' + k, k, ix + 34, 662, 24, '#F5F6F8', 1.8);
  text(ds, 'ILab ' + k, k, ix, 704, 92, 20, { fontSize: 11, textAlign: 'center', fill: '#A1A6B5' });
});

// Section 4: Calendar Day Cell Anatomy (Dark + Light)
line(ds, 'DS Div3', 60, 824, 1980, '#262A34', 1);
text(ds, 'Sec Cells', '04 · DUAL-DATE CALENDAR DAY CELL STATES (DARK & LIGHT)', 60, 848, 800, 24, { fontSize: 12, fontStyle: 'Bold', letterSpacing: '1.5', fill: '#818CF8' });

const cellStates = [
  { label: 'Default', g: '12', my: 'ဆန်း ၆', phase: 'waxing', events: 1 },
  { label: 'Today (Selected)', g: '27', my: 'ဆုတ် ၆', phase: 'waning', today: true, events: 2 },
  { label: 'Full Moon + Holiday', g: '21', my: 'လပြည့်', phase: 'full', sabbath: true, holiday: 'တန်ဆောင်တိုင်' },
  { label: 'Sabbath (8th)', g: '14', my: 'ဆန်း ၈', phase: 'waxing', sabbath: true },
  { label: 'Sabbath Eve', g: '28', my: 'ဆုတ် ၇', phase: 'waning', sabbathEve: true },
  { label: 'New Moon', g: '6', my: 'လကွယ်', phase: 'new', sabbath: true },
];

function drawCellAnatomy(parent, t, x, y, cell) {
  const bg = cell.today ? t.indigoSoft : cell.holiday ? t.vermilionSoft : cell.sabbath ? t.goldSoft : t.surface;
  const stroke = cell.today ? t.indigo : cell.holiday ? t.vermilion : cell.sabbath ? t.gold : t.border;
  rect(parent, 'Cell ' + cell.label, x, y, 148, 108, { fill: bg, cornerRadius: 16, stroke, strokeWeight: cell.today ? 2 : 1 });
  text(parent, 'CG ' + cell.g, cell.g, x + 14, y + 12, 48, 28, {
    fontSize: 20, fontStyle: 'Bold', fill: cell.holiday ? t.vermilion : cell.today ? t.indigo : t.text
  });
  drawMoon(parent, cell.phase, x + 114, y + 14, 18, t);
  text(parent, 'CM ' + cell.g, cell.my, x + 14, y + 48, 120, 24, {
    fontSize: 12, fontStyle: 'Medium', fill: cell.sabbath ? t.gold : t.text2
  });
  if (cell.holiday) {
    text(parent, 'CHol', cell.holiday, x + 14, y + 74, 122, 22, { fontSize: 10, fontStyle: 'Bold', fill: t.vermilion });
  } else if (cell.sabbath) {
    text(parent, 'CSab', 'ဥပုသ်နေ့', x + 14, y + 74, 100, 22, { fontSize: 10, fontStyle: 'Bold', fill: t.gold });
  } else if (cell.sabbathEve) {
    text(parent, 'CEve', 'အဖိတ်နေ့', x + 14, y + 74, 100, 22, { fontSize: 10, fontStyle: 'Medium', fill: t.teal });
  }
  if (cell.events) {
    for (let e = 0; e < cell.events; e++) {
      ellipse(parent, 'EvDot', x + 14 + e * 10, y + 84, 6, 6, { fill: e === 0 ? t.indigo : t.teal });
    }
  }
}

rect(ds, 'Cells Dark Tray', 60, 888, 976, 180, { fill: '#13151A', cornerRadius: 20, stroke: '#262A34', strokeWeight: 1 });
rect(ds, 'Cells Light Tray', 1064, 888, 976, 180, { fill: '#F5F5F7', cornerRadius: 20, stroke: '#D8D8DF', strokeWeight: 1 });

cellStates.forEach((cell, i) => {
  drawCellAnatomy(ds, THEME.dark, 80 + i * 158, 908, cell);
  text(ds, 'CLD ' + i, cell.label, 80 + i * 158, 1028, 148, 22, { fontSize: 11, textAlign: 'center', fill: '#A1A6B5' });
  drawCellAnatomy(ds, THEME.light, 1084 + i * 158, 908, cell);
  text(ds, 'CLL ' + i, cell.label, 1084 + i * 158, 1028, 148, 22, { fontSize: 11, textAlign: 'center', fill: '#5A5D68' });
});

// Architecture Footer Note
rect(ds, 'Arch Banner', 60, 1104, 1980, 120, { fill: '#17191F', cornerRadius: 18, stroke: '#2E3340', strokeWeight: 1 });
text(ds, 'Arch T', 'Architecture & Platform Guardrails', 92, 1126, 420, 26, { fontSize: 15, fontStyle: 'Bold', fill: '#F2C94C' });
text(ds, 'Arch B', 'Targets: iOS 18+ · macOS 15+ · watchOS 11+ (Xcode 27.2 / Swift 6.4)  ·  Liquid Glass via #available(iOS 26, macOS 26, watchOS 26, *) with .ultraThinMaterial fallback  ·  MyCalCore zero-dependency Swift Package ported from projects/life/mycal  ·  EventKit Read + Quick Add  ·  Local Sabbath Eve Notifications', 92, 1160, 1916, 44, {
  fontSize: 13, fill: '#A1A6B5'
});


// =========================================================================
// PAGE 2: 02 macOS
// =========================================================================
addPage('02 macOS', '#08090C');

function buildMacMainWindow(mode, ox, oy) {
  const t = THEME[mode];
  const win = frame('macOS — Month & Inspector (' + (mode === 'dark' ? 'Dark' : 'Light') + ')', ox, oy, 1280, 820, {
    fill: t.canvas,
    cornerRadius: 20,
    stroke: t.border,
    strokeWeight: 1.5,
  });

  // Top Glass Toolbar (64px)
  rect(win, 'Toolbar', 0, 0, 1280, 64, { fill: t.surface });
  line(win, 'TB Line', 0, 63, 1280, t.border, 1);

  // macOS Traffic Lights
  ellipse(win, 'TL Close', 20, 26, 12, 12, { fill: '#FF5F57' });
  ellipse(win, 'TL Min', 40, 26, 12, 12, { fill: '#FEBC2E' });
  ellipse(win, 'TL Max', 60, 26, 12, 12, { fill: '#28C840' });

  // Segmented Control (Month | Year | Converter | Baydin)
  rect(win, 'Seg BG', 96, 16, 336, 32, { fill: t.subtle, cornerRadius: 10 });
  rect(win, 'Seg Active', 100, 19, 82, 26, { fill: t.elevated, cornerRadius: 8, stroke: t.border, strokeWeight: 1 });
  ['Month', 'Year', 'Converter', 'Baydin'].forEach((tab, i) => {
    text(win, 'Seg ' + tab, tab, 100 + i * 82, 24, 82, 20, {
      fontSize: 12, fontStyle: i === 0 ? 'Bold' : 'Medium', textAlign: 'center', fill: i === 0 ? t.text : t.text2
    });
  });

  // Center Month Navigation
  rect(win, 'Prev Btn', 492, 17, 30, 30, { fill: t.subtle, cornerRadius: 8 });
  drawIcon(win, 'Prev Ic', 'chevronLeft', 499, 24, 16, t.text);
  text(win, 'Month Title', 'November 2026  ·  တန်ဆောင်မုန်း ၁၃၈၈', 534, 18, 360, 30, {
    fontSize: 15, fontStyle: 'Bold', textAlign: 'center', fill: t.text
  });
  rect(win, 'Next Btn', 906, 17, 30, 30, { fill: t.subtle, cornerRadius: 8 });
  drawIcon(win, 'Next Ic', 'chevronRight', 913, 24, 16, t.text);

  // Right Toolbar Actions
  rect(win, 'Today Btn', 1016, 17, 68, 30, { fill: t.subtle, cornerRadius: 8, stroke: t.border, strokeWeight: 1 });
  text(win, 'Today Txt', 'Today', 1016, 23, 68, 20, { fontSize: 12, fontStyle: 'Medium', textAlign: 'center', fill: t.text });

  rect(win, 'Lang Pill', 1096, 17, 72, 30, { fill: t.goldSoft, cornerRadius: 8, stroke: t.gold, strokeWeight: 1 });
  text(win, 'Lang Txt', 'မြန်မာ', 1096, 20, 72, 24, { fontSize: 12, fontStyle: 'Bold', textAlign: 'center', fill: t.gold });

  rect(win, 'Add Btn', 1180, 17, 34, 30, { fill: t.indigo, cornerRadius: 8 });
  drawIcon(win, 'Add Ic', 'plus', 1189, 24, 16, '#FFFFFF', 2);

  rect(win, 'Insp Btn', 1226, 17, 34, 30, { fill: t.subtle, cornerRadius: 8, stroke: t.border, strokeWeight: 1 });
  drawIcon(win, 'Insp Ic', 'sidebar', 1235, 24, 16, t.text, 1.8);

  // Main Calendar Area (Left: 912px wide)
  const weekdays = [
    ['Sun', 'တနင်္ဂနွေ'],
    ['Mon', 'တနင်္လာ'],
    ['Tue', 'အင်္ဂါ'],
    ['Wed', 'ဗုဒ္ဓဟူး'],
    ['Thu', 'ကြာသပတေး'],
    ['Fri', 'သောကြာ'],
    ['Sat', 'စနေ'],
  ];
  weekdays.forEach(([en, my], i) => {
    const cx = 24 + i * 124;
    text(win, 'WDE ' + en, en, cx, 80, 32, 18, { fontSize: 11, fontStyle: 'Bold', fill: i === 0 ? t.vermilion : t.text2 });
    text(win, 'WDM ' + en, my, cx + 36, 77, 80, 22, { fontSize: 10, fill: t.text3 });
  });

  // 5-week November 2026 Grid (30 days + 5 Dec days)
  for (let idx = 0; idx < 35; idx++) {
    const col = idx % 7;
    const row = Math.floor(idx / 7);
    const cx = 24 + col * 124;
    const cy = 108 + row * 134;
    if (idx < 30) {
      const d = NOV_2026[idx];
      const bg = d.today ? t.indigoSoft : d.holiday ? t.vermilionSoft : d.sabbath ? t.goldSoft : t.surface;
      const stroke = d.today ? t.indigo : d.holiday ? t.vermilion : d.sabbath ? t.gold : t.border;
      rect(win, 'Day ' + d.g, cx, cy, 116, 124, { fill: bg, cornerRadius: 14, stroke, strokeWeight: d.today ? 2 : 1 });
      text(win, 'DG ' + d.g, String(d.g), cx + 12, cy + 10, 36, 26, {
        fontSize: 18, fontStyle: 'Bold', fill: d.holiday || col === 0 ? t.vermilion : d.today ? t.indigo : t.text
      });
      if (d.phase === 'full' || d.phase === 'new' || d.sabbath || d.today) {
        drawMoon(win, d.phase, cx + 88, cy + 12, 16, t);
      }
      text(win, 'DM ' + d.g, d.my, cx + 12, cy + 42, 96, 22, {
        fontSize: 11, fontStyle: d.sabbath ? 'Bold' : 'Medium', fill: d.sabbath ? t.gold : t.text2
      });
      if (d.holiday) {
        rect(win, 'HolPill ' + d.g, cx + 10, cy + 70, 96, 22, { fill: t.vermilion, cornerRadius: 6 });
        text(win, 'HolTxt ' + d.g, d.holiday, cx + 12, cy + 71, 92, 20, { fontSize: 9.5, fontStyle: 'Bold', textAlign: 'center', fill: '#FFFFFF' });
      } else if (d.sabbath) {
        text(win, 'SabTxt ' + d.g, 'ဥပုသ်', cx + 12, cy + 70, 80, 22, { fontSize: 10.5, fontStyle: 'Bold', fill: t.gold });
      } else if (d.sabbathEve) {
        text(win, 'EveTxt ' + d.g, 'အဖိတ်', cx + 12, cy + 70, 80, 22, { fontSize: 10.5, fill: t.teal });
      }
      if (d.events) {
        for (let e = 0; e < d.events; e++) {
          ellipse(win, 'Ev ' + d.g + '_' + e, cx + 12 + e * 10, cy + 104, 6, 6, { fill: e === 0 ? t.indigo : t.teal });
        }
      }
    } else {
      // Dec 1..5 muted cells
      const decDay = idx - 29;
      rect(win, 'Dec ' + decDay, cx, cy, 116, 124, { fill: t.canvas, cornerRadius: 14, stroke: t.border, strokeWeight: 1, opacity: 0.45 });
      text(win, 'DecG ' + decDay, 'Dec ' + decDay, cx + 12, cy + 12, 60, 22, { fontSize: 13, fill: t.text3 });
    }
  }

  // Footer Legend under grid
  ellipse(win, 'Leg1', 28, 790, 8, 8, { fill: t.gold });
  text(win, 'Leg1T', 'Full Moon / ဥပုသ်', 42, 784, 130, 22, { fontSize: 11, fill: t.text2 });
  ellipse(win, 'Leg2', 180, 790, 8, 8, { fill: t.vermilion });
  text(win, 'Leg2T', 'Public Holiday', 194, 784, 110, 22, { fontSize: 11, fill: t.text2 });
  ellipse(win, 'Leg3', 310, 790, 8, 8, { fill: t.teal });
  text(win, 'Leg3T', 'အဖိတ် (Sabbath Eve)', 324, 784, 140, 22, { fontSize: 11, fill: t.text2 });
  ellipse(win, 'Leg4', 474, 790, 8, 8, { fill: t.indigo });
  text(win, 'Leg4T', 'Apple Calendar (EventKit)', 488, 784, 180, 22, { fontSize: 11, fill: t.text2 });

  // Right Day Inspector (368px wide, x=912..1280)
  rect(win, 'Inspector BG', 912, 64, 368, 756, { fill: t.surface });
  line(win, 'Insp Sep', 912, 64, 1, t.border, 756);

  // Hero Selected Day Card
  rect(win, 'Hero Card', 936, 88, 320, 176, { fill: t.elevated, cornerRadius: 18, stroke: t.border, strokeWeight: 1 });
  drawMoon(win, 'waning', 956, 108, 44, t);
  pill(win, 'Today · Fri', 1152, 108, 88, 26, t.indigoSoft, t.indigo, 11);
  text(win, 'Insp GDate', 'Friday, November 27, 2026', 1016, 110, 136, 36, { fontSize: 12, fontStyle: 'Medium', fill: t.text2 });
  text(win, 'Insp MyTitle', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆ ရက်', 956, 166, 284, 34, { fontSize: 16, fontStyle: 'Bold', fill: t.text });
  text(win, 'Insp MySub', 'မြန်မာသက္ကရာဇ် ၁၃၈၈ · သာသနာနှစ် ၂၅၇၀', 956, 202, 284, 24, { fontSize: 12, fill: t.gold });
  pill(win, 'အဖိတ်နေ့ မနက်ဖြန် (Nov 28)', 956, 230, 196, 24, t.tealSoft, t.teal, 10.5);

  // EventKit Events Section
  text(win, 'Ev Sec', 'APPLE CALENDAR EVENTS', 936, 284, 220, 18, { fontSize: 10.5, fontStyle: 'Bold', letterSpacing: '1', fill: t.text3 });
  rect(win, 'Ev Card 1', 936, 310, 320, 56, { fill: t.elevated, cornerRadius: 12, stroke: t.border, strokeWeight: 1 });
  rect(win, 'Ev Bar 1', 948, 322, 4, 32, { fill: t.indigo, cornerRadius: 2 });
  text(win, 'Ev1 T', 'Design Review — MyCal Apple', 964, 318, 200, 20, { fontSize: 12.5, fontStyle: 'Bold', fill: t.text });
  text(win, 'Ev1 S', '10:00 AM – 10:45 AM · Work', 964, 340, 200, 18, { fontSize: 11, fill: t.text2 });

  rect(win, 'Ev Card 2', 936, 376, 320, 56, { fill: t.elevated, cornerRadius: 12, stroke: t.border, strokeWeight: 1 });
  rect(win, 'Ev Bar 2', 948, 388, 4, 32, { fill: t.teal, cornerRadius: 2 });
  text(win, 'Ev2 T', 'Dinner with Family', 964, 384, 200, 20, { fontSize: 12.5, fontStyle: 'Bold', fill: t.text });
  text(win, 'Ev2 S', '7:00 PM – 8:30 PM · Personal', 964, 406, 200, 18, { fontSize: 11, fill: t.text2 });

  // Almanac & Baydin Section
  text(win, 'Bay Sec', 'ALMANAC & BAYDIN · ဗေဒင်', 936, 454, 260, 20, { fontSize: 10.5, fontStyle: 'Bold', letterSpacing: '1', fill: t.text3 });
  rect(win, 'Bay Card', 936, 482, 320, 196, { fill: t.elevated, cornerRadius: 16, stroke: t.border, strokeWeight: 1 });

  const bayRows = [
    ['Almanac', 'ရက်ရာဇာ (Auspicious)', t.gold],
    ['Maharbote', 'ရာဇာ (Raza)', t.text],
    ['Chinese Zodiac', 'မြင်းနှစ် (Horse)', t.text],
    ['Western Zodiac', 'ဓနုရာသီ (Sagittarius)', t.text],
    ['Numerology', '1 · ဝါကြီးထပ်နှစ် (Big Watat)', t.text2],
  ];
  bayRows.forEach(([k, v, col], i) => {
    const ry = 498 + i * 35;
    text(win, 'BK ' + i, k, 954, ry, 114, 22, { fontSize: 11.5, fill: t.text2 });
    text(win, 'BV ' + i, v, 1072, ry - 2, 170, 24, { fontSize: 12, fontStyle: 'Medium', textAlign: 'right', fill: col });
    if (i < bayRows.length - 1) line(win, 'BL ' + i, 954, ry + 26, 284, t.border, 1);
  });

  // Thingyan Countdown Footer Card
  rect(win, 'Th Card', 936, 698, 320, 96, { fill: t.vermilionSoft, cornerRadius: 16, stroke: t.vermilion, strokeWeight: 1 });
  text(win, 'Th T', 'သင်္ကြန် ၁၃၈၉ · Thingyan Countdown', 954, 712, 284, 24, { fontSize: 12.5, fontStyle: 'Bold', fill: t.vermilion });
  text(win, 'Th D', '137 days until Akya Day (Apr 13, 2027)', 954, 742, 284, 20, { fontSize: 12, fill: t.text });
  text(win, 'Th S', 'New Year Day: Apr 16, 2027', 954, 764, 284, 18, { fontSize: 11, fill: t.text2 });
}

buildMacMainWindow('dark', 0, 0);
buildMacMainWindow('light', 1340, 0);

// macOS Menu Bar Popover (Dark & Light)
function buildMenuBarPopover(mode, ox, oy) {
  const t = THEME[mode];
  const f = frame('macOS — Menu Bar Popover (' + (mode === 'dark' ? 'Dark' : 'Light') + ')', ox, oy, 360, 500, {
    fill: t.canvas,
    cornerRadius: 18,
    stroke: t.border,
    strokeWeight: 1.5,
  });

  // Menu bar strip at top
  rect(f, 'MB Strip', 0, 0, 360, 36, { fill: mode === 'dark' ? '#090A0D' : '#E5E6EC' });
  rect(f, 'MB Item', 176, 5, 168, 26, { fill: t.elevated, cornerRadius: 7, stroke: t.border, strokeWeight: 1 });
  drawMoon(f, 'waning', 186, 11, 14, t);
  text(f, 'MB Txt', 'တန်ဆောင်မုန်း ၆', 206, 8, 132, 22, { fontSize: 11.5, fontStyle: 'Medium', fill: t.text });

  // Popover Body
  rect(f, 'Pop Card', 16, 48, 328, 436, { fill: t.surface, cornerRadius: 18, stroke: t.border, strokeWeight: 1 });
  drawMoon(f, 'waning', 34, 68, 34, t);
  text(f, 'Pop My', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆', 80, 66, 248, 26, { fontSize: 14, fontStyle: 'Bold', fill: t.text });
  text(f, 'Pop Sub', 'Fri, Nov 27, 2026 · ၁၃၈၈ · BE ၂၅၇၀', 80, 92, 248, 20, { fontSize: 11, fill: t.gold });
  line(f, 'Pop Div1', 32, 122, 296, t.border, 1);

  // Mini Month Grid (Nov 2026)
  ['S','M','T','W','T','F','S'].forEach((w, i) => {
    text(f, 'MW ' + i, w, 34 + i * 42, 132, 36, 18, { fontSize: 10.5, fontStyle: 'Bold', textAlign: 'center', fill: i === 0 ? t.vermilion : t.text3 });
  });
  for (let i = 0; i < 30; i++) {
    const col = i % 7;
    const row = Math.floor(i / 7);
    const d = NOV_2026[i];
    const x = 34 + col * 42;
    const y = 154 + row * 38;
    if (d.today || d.holiday || d.sabbath) {
      rect(f, 'MC ' + d.g, x + 2, y, 32, 32, {
        fill: d.today ? t.indigo : d.holiday ? t.vermilionSoft : t.goldSoft,
        cornerRadius: 10,
      });
    }
    text(f, 'MG ' + d.g, String(d.g), x + 2, y + 6, 32, 20, {
      fontSize: 12, fontStyle: d.today || d.holiday ? 'Bold' : 'Medium', textAlign: 'center',
      fill: d.today ? '#FFFFFF' : d.holiday ? t.vermilion : d.sabbath ? t.gold : t.text
    });
  }

  line(f, 'Pop Div2', 32, 354, 296, t.border, 1);
  // Upcoming Strip
  rect(f, 'Up1', 32, 366, 296, 32, { fill: t.tealSoft, cornerRadius: 9 });
  text(f, 'Up1T', 'Tomorrow · အဖိတ်နေ့ (Sabbath Eve)', 44, 372, 272, 22, { fontSize: 11, fontStyle: 'Medium', fill: t.teal });
  rect(f, 'Up2', 32, 404, 296, 32, { fill: t.goldSoft, cornerRadius: 9 });
  text(f, 'Up2T', 'Sun Nov 29 · ဥပုသ်နေ့ (Sabbath)', 44, 410, 272, 22, { fontSize: 11, fontStyle: 'Bold', fill: t.gold });

  // Footer
  text(f, 'Open App', 'Open MyCal ⌘O', 34, 450, 140, 20, { fontSize: 11.5, fontStyle: 'Medium', fill: t.indigo });
  text(f, 'Quit App', 'Settings ⌘,', 220, 450, 108, 20, { fontSize: 11.5, textAlign: 'right', fill: t.text2 });
}

buildMenuBarPopover('dark', 0, 880);
buildMenuBarPopover('light', 400, 880);

// macOS Desktop Widgets + Quick Add Sheet
const macWidgets = frame('macOS — Desktop Widgets (Small & Medium)', 800, 880, 620, 500, {
  fill: '#111318',
  cornerRadius: 20,
  stroke: '#2E3340',
  strokeWeight: 1,
});
text(macWidgets, 'MW Title', 'macOS Desktop Widgets (WidgetKit)', 32, 28, 400, 26, { fontSize: 16, fontStyle: 'Bold', fill: '#F5F6F8' });

// Small Widget Dark
rect(macWidgets, 'WS Dark', 32, 74, 176, 176, { fill: '#17191F', cornerRadius: 24, stroke: '#2E3340', strokeWeight: 1 });
drawMoon(macWidgets, 'waning', 52, 92, 30, THEME.dark);
text(macWidgets, 'WSD D', '27', 132, 90, 56, 34, { fontSize: 28, fontStyle: 'Bold', textAlign: 'right', fill: '#F5F6F8' });
text(macWidgets, 'WSD M', 'တန်ဆောင်မုန်း', 52, 140, 140, 24, { fontSize: 13, fontStyle: 'Bold', fill: '#F2C94C' });
text(macWidgets, 'WSD F', 'လပြည့်ကျော် ၆ ရက်', 52, 166, 140, 22, { fontSize: 12, fill: '#F5F6F8' });
text(macWidgets, 'WSD Y', '၁၃၈၈ · BE ၂၅၇၀', 52, 198, 140, 20, { fontSize: 11, fill: '#A1A6B5' });

// Medium Widget Dark
rect(macWidgets, 'WM Dark', 228, 74, 360, 176, { fill: '#17191F', cornerRadius: 24, stroke: '#2E3340', strokeWeight: 1 });
drawMoon(macWidgets, 'waning', 248, 94, 36, THEME.dark);
text(macWidgets, 'WMD T', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆', 296, 94, 276, 26, { fontSize: 14, fontStyle: 'Bold', fill: '#F5F6F8' });
text(macWidgets, 'WMD S', 'Fri, Nov 27 · ၁၃၈၈ · BE ၂၅၇၀', 296, 120, 276, 20, { fontSize: 11.5, fill: '#F2C94C' });
line(macWidgets, 'WMD L', 248, 152, 320, '#2E3340', 1);
pill(macWidgets, 'Tomorrow · အဖိတ်', 248, 166, 148, 28, '#132A29', '#2DD4BF', 11);
pill(macWidgets, 'Sun 29 · ဥပုသ်', 408, 166, 156, 28, '#2C2514', '#F2C94C', 11);
text(macWidgets, 'WMD B', 'ရက်ရာဇာ  ·  2 Apple Calendar events today', 248, 208, 320, 22, { fontSize: 11.5, fill: '#A1A6B5' });

// Light Row
rect(macWidgets, 'WS Light', 32, 278, 176, 176, { fill: '#FFFFFF', cornerRadius: 24, stroke: '#D8D8DF', strokeWeight: 1 });
drawMoon(macWidgets, 'full', 52, 296, 30, THEME.light);
text(macWidgets, 'WSL D', '21', 132, 294, 56, 34, { fontSize: 28, fontStyle: 'Bold', textAlign: 'right', fill: '#D93829' });
text(macWidgets, 'WSL M', 'တန်ဆောင်မုန်း', 52, 344, 140, 24, { fontSize: 13, fontStyle: 'Bold', fill: '#B8860B' });
text(macWidgets, 'WSL F', 'လပြည့်နေ့ · ဥပုသ်', 52, 370, 140, 22, { fontSize: 12, fontStyle: 'Bold', fill: '#111216' });
text(macWidgets, 'WSL Y', 'တန်ဆောင်တိုင်ပွဲတော်', 52, 402, 144, 20, { fontSize: 11, fill: '#D93829' });

rect(macWidgets, 'WM Light', 228, 278, 360, 176, { fill: '#FFFFFF', cornerRadius: 24, stroke: '#D8D8DF', strokeWeight: 1 });
drawMoon(macWidgets, 'full', 248, 298, 36, THEME.light);
text(macWidgets, 'WML T', 'တန်ဆောင်မုန်း လပြည့်နေ့', 296, 298, 276, 26, { fontSize: 14, fontStyle: 'Bold', fill: '#111216' });
text(macWidgets, 'WML S', 'Sat, Nov 21 · Public Holiday & Sabbath', 296, 324, 276, 20, { fontSize: 11.5, fill: '#D93829' });
line(macWidgets, 'WML L', 248, 356, 320, '#D8D8DF', 1);
pill(macWidgets, 'ဥပုသ်နေ့', 248, 370, 110, 28, '#FDF6E3', '#B8860B', 11);
pill(macWidgets, 'တန်ဆောင်တိုင်', 368, 370, 134, 28, '#FDECEB', '#D93829', 11);
text(macWidgets, 'WML B', 'မြန်မာသက္ကရာဇ် ၁၃၈၈ · သာသနာနှစ် ၂၅၇၀', 248, 412, 320, 22, { fontSize: 11.5, fill: '#5A5D68' });

// macOS Quick Add Event Sheet
const macQA = frame('macOS — Quick Add Event Sheet', 1460, 880, 440, 420, {
  fill: '#17191F',
  cornerRadius: 20,
  stroke: '#383E4F',
  strokeWeight: 1.5,
});
text(macQA, 'QA Title', 'Quick Add Event', 28, 26, 220, 26, { fontSize: 16, fontStyle: 'Bold', fill: '#F5F6F8' });
text(macQA, 'QA Sub', 'Saves directly to your Apple Calendar (EventKit)', 28, 54, 340, 20, { fontSize: 11.5, fill: '#A1A6B5' });
rect(macQA, 'QA In1', 28, 92, 384, 42, { fill: '#20232B', cornerRadius: 10, stroke: '#2E3340', strokeWeight: 1 });
text(macQA, 'QA In1T', 'Waso Robe Offering · ဝါဆိုသင်္ကန်းကပ်', 42, 102, 356, 24, { fontSize: 13, fill: '#F5F6F8' });
rect(macQA, 'QA In2', 28, 148, 384, 42, { fill: '#20232B', cornerRadius: 10, stroke: '#2E3340', strokeWeight: 1 });
text(macQA, 'QA In2L', 'Date', 42, 159, 52, 20, { fontSize: 12, fill: '#A1A6B5' });
text(macQA, 'QA In2V', 'Nov 29, 2026 (တန်ဆောင်မုန်း ဆုတ် ၈ · ဥပုသ်)', 102, 158, 298, 22, { fontSize: 12, textAlign: 'right', fill: '#F2C94C' });
rect(macQA, 'QA In3', 28, 204, 186, 42, { fill: '#20232B', cornerRadius: 10, stroke: '#2E3340', strokeWeight: 1 });
text(macQA, 'QA In3T', '09:00 AM', 42, 215, 158, 20, { fontSize: 12.5, fill: '#F5F6F8' });
rect(macQA, 'QA In4', 226, 204, 186, 42, { fill: '#20232B', cornerRadius: 10, stroke: '#2E3340', strokeWeight: 1 });
text(macQA, 'QA In4T', '10:30 AM', 240, 215, 158, 20, { fontSize: 12.5, fill: '#F5F6F8' });
rect(macQA, 'QA In5', 28, 260, 384, 42, { fill: '#20232B', cornerRadius: 10, stroke: '#2E3340', strokeWeight: 1 });
ellipse(macQA, 'QA CalD', 44, 276, 10, 10, { fill: '#2DD4BF' });
text(macQA, 'QA CalT', 'Personal (iCloud)', 64, 271, 200, 20, { fontSize: 12.5, fill: '#F5F6F8' });
rect(macQA, 'QA Cancel', 210, 350, 94, 38, { fill: '#262A34', cornerRadius: 10 });
text(macQA, 'QA CanT', 'Cancel', 210, 360, 94, 20, { fontSize: 13, fontStyle: 'Medium', textAlign: 'center', fill: '#A1A6B5' });
rect(macQA, 'QA Save', 316, 350, 96, 38, { fill: '#818CF8', cornerRadius: 10 });
text(macQA, 'QA SavT', 'Add Event', 316, 360, 96, 20, { fontSize: 13, fontStyle: 'Bold', textAlign: 'center', fill: '#FFFFFF' });


// =========================================================================
// PAGE 3: 03 iOS (iPhone 16 Pro 393×852)
// =========================================================================
addPage('03 iOS', '#08090C');

function drawIOSChrome(f, t, activeTab) {
  // Status Bar + Dynamic Island
  text(f, 'SB Time', '9:41', 28, 16, 60, 20, { fontSize: 14, fontStyle: 'Bold', fill: t.text });
  rect(f, 'Island', 136, 12, 120, 32, { fill: '#000000', cornerRadius: 16 });
  rect(f, 'Batt', 340, 20, 24, 12, { fill: 'none', stroke: t.text, strokeWeight: 1.5, cornerRadius: 3 });
  rect(f, 'BattF', 343, 23, 16, 6, { fill: t.text, cornerRadius: 1.5 });

  // Floating Liquid Glass 4-Tab Bar (bottom)
  rect(f, 'TabBar', 16, 768, 361, 64, { fill: t.elevated, cornerRadius: 32, stroke: t.glassStroke, strokeWeight: 1 });
  const tabs = [
    ['Calendar', 'calendar'],
    ['Today', 'sun'],
    ['Converter', 'swap'],
    ['Settings', 'settings'],
  ];
  tabs.forEach(([lbl, ic], i) => {
    const tx = 26 + i * 86;
    const isAct = i === activeTab;
    if (isAct) {
      rect(f, 'TabAct ' + lbl, tx, 774, 82, 52, { fill: t.indigoSoft, cornerRadius: 26 });
    }
    drawIcon(f, 'TIc ' + lbl, ic, tx + 31, 782, 20, isAct ? t.indigo : t.text2, 1.8);
    text(f, 'TLb ' + lbl, lbl, tx, 806, 82, 16, {
      fontSize: 10, fontStyle: isAct ? 'Bold' : 'Medium', textAlign: 'center', fill: isAct ? t.indigo : t.text2
    });
  });
}

function buildIOSCalendar(mode, ox) {
  const t = THEME[mode];
  const f = frame('iOS — Calendar Tab (' + (mode === 'dark' ? 'Dark' : 'Light') + ')', ox, 0, 393, 852, {
    fill: t.canvas,
    cornerRadius: 48,
    stroke: t.border,
    strokeWeight: 2,
  });

  // Header
  text(f, 'H1', 'November 2026', 20, 62, 220, 30, { fontSize: 22, fontStyle: 'Bold', fill: t.text });
  text(f, 'H2', 'တန်ဆောင်မုန်း ၁၃၈၈ · BE ၂၅၇၀', 20, 94, 240, 24, { fontSize: 12.5, fontStyle: 'Medium', fill: t.gold });
  rect(f, 'AddB', 337, 66, 36, 36, { fill: t.indigo, cornerRadius: 18 });
  drawIcon(f, 'AddI', 'plus', 346, 75, 18, '#FFFFFF', 2);
  rect(f, 'TodayB', 268, 68, 60, 32, { fill: t.subtle, cornerRadius: 16 });
  text(f, 'TodayT', 'Today', 268, 75, 60, 18, { fontSize: 12, fontStyle: 'Medium', textAlign: 'center', fill: t.text });

  // Weekday Row
  ['S','M','T','W','T','F','S'].forEach((w, i) => {
    text(f, 'W ' + i, w, 16 + i * 52, 132, 48, 18, { fontSize: 11, fontStyle: 'Bold', textAlign: 'center', fill: i === 0 ? t.vermilion : t.text3 });
  });

  // 5-week Compact Dual-Date Grid
  for (let i = 0; i < 30; i++) {
    const col = i % 7;
    const row = Math.floor(i / 7);
    const d = NOV_2026[i];
    const cx = 16 + col * 52;
    const cy = 156 + row * 68;
    const bg = d.today ? t.indigoSoft : d.holiday ? t.vermilionSoft : d.sabbath ? t.goldSoft : t.surface;
    const stroke = d.today ? t.indigo : d.holiday ? t.vermilion : d.sabbath ? t.gold : t.border;
    rect(f, 'IC ' + d.g, cx, cy, 48, 62, { fill: bg, cornerRadius: 12, stroke, strokeWeight: d.today ? 2 : 1 });
    text(f, 'IG ' + d.g, String(d.g), cx, cy + 6, 48, 22, {
      fontSize: 15, fontStyle: 'Bold', textAlign: 'center',
      fill: d.holiday || col === 0 ? t.vermilion : d.today ? t.indigo : t.text
    });
    text(f, 'IM ' + d.g, d.my.replace('တန်ဆောင် ', 'ဆန်း '), cx + 2, cy + 30, 44, 18, {
      fontSize: 8.5, fontStyle: d.sabbath ? 'Bold' : 'Medium', textAlign: 'center',
      fill: d.sabbath ? t.gold : t.text2
    });
    if (d.events) {
      ellipse(f, 'IE ' + d.g, cx + 21, cy + 51, 5, 5, { fill: t.indigo });
    } else if (d.phase === 'full') {
      ellipse(f, 'IF ' + d.g, cx + 21, cy + 51, 5, 5, { fill: t.gold });
    }
  }

  // Selected Day Bottom Detail Card
  rect(f, 'DetCard', 16, 510, 361, 240, { fill: t.surface, cornerRadius: 24, stroke: t.border, strokeWeight: 1 });
  drawMoon(f, 'waning', 34, 528, 36, t);
  text(f, 'DT1', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆ ရက်', 82, 526, 276, 26, { fontSize: 14.5, fontStyle: 'Bold', fill: t.text });
  text(f, 'DT2', 'Fri, Nov 27 · ရက်ရာဇာ · မဟာဘုတ် ရာဇာ', 82, 554, 276, 22, { fontSize: 11.5, fill: t.gold });
  pill(f, 'Tomorrow · အဖိတ်နေ့', 34, 586, 152, 24, t.tealSoft, t.teal, 10.5);
  pill(f, 'Sun Nov 29 · ဥပုသ်နေ့', 196, 586, 160, 24, t.goldSoft, t.gold, 10.5);
  line(f, 'DLine', 34, 624, 325, t.border, 1);

  // Inline EventKit Events
  rect(f, 'DE1', 34, 636, 325, 44, { fill: t.elevated, cornerRadius: 12, stroke: t.border, strokeWeight: 1 });
  rect(f, 'DE1B', 44, 646, 4, 24, { fill: t.indigo, cornerRadius: 2 });
  text(f, 'DE1T', 'Design Review — MyCal Apple', 58, 642, 200, 18, { fontSize: 12, fontStyle: 'Bold', fill: t.text });
  text(f, 'DE1S', '10:00 AM · Work', 58, 660, 180, 16, { fontSize: 10.5, fill: t.text2 });

  rect(f, 'DE2', 34, 690, 325, 44, { fill: t.elevated, cornerRadius: 12, stroke: t.border, strokeWeight: 1 });
  rect(f, 'DE2B', 44, 700, 4, 24, { fill: t.teal, cornerRadius: 2 });
  text(f, 'DE2T', 'Dinner with Family', 58, 696, 200, 18, { fontSize: 12, fontStyle: 'Bold', fill: t.text });
  text(f, 'DE2S', '7:00 PM · Personal', 58, 714, 180, 16, { fontSize: 10.5, fill: t.text2 });

  drawIOSChrome(f, t, 0);
}

buildIOSCalendar('dark', 0);
buildIOSCalendar('light', 433);

// iOS Today Tab (Dark)
{
  const t = THEME.dark;
  const f = frame('iOS — Today Tab (Dark)', 866, 0, 393, 852, {
    fill: t.canvas, cornerRadius: 48, stroke: t.border, strokeWeight: 2,
  });
  text(f, 'TD H', 'Today', 20, 62, 160, 32, { fontSize: 24, fontStyle: 'Bold', fill: t.text });
  text(f, 'TD G', 'Friday, November 27, 2026', 20, 96, 240, 22, { fontSize: 13, fill: t.text2 });

  // Hero Lunar Card
  rect(f, 'Hero', 16, 130, 361, 224, { fill: t.surface, cornerRadius: 26, stroke: t.border, strokeWeight: 1 });
  drawMoon(f, 'waning', 164, 152, 64, t);
  text(f, 'HM1', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆ ရက်', 28, 230, 337, 32, { fontSize: 18, fontStyle: 'Bold', textAlign: 'center', fill: t.text });
  text(f, 'HM2', 'မြန်မာသက္ကရာဇ် ၁၃၈၈  ·  သာသနာနှစ် ၂၅၇၀', 28, 268, 337, 24, { fontSize: 13, textAlign: 'center', fill: t.gold });
  pill(f, 'ဝါကြီးထပ်နှစ် (Big Watat)', 106, 304, 180, 28, t.indigoSoft, t.indigo, 11.5);

  // Thingyan Countdown Banner
  rect(f, 'ThB', 16, 370, 361, 86, { fill: t.vermilionSoft, cornerRadius: 20, stroke: t.vermilion, strokeWeight: 1 });
  text(f, 'ThT', 'သင်္ကြန် ၁၃၈၉ Countdown', 34, 384, 240, 24, { fontSize: 14, fontStyle: 'Bold', fill: t.vermilion });
  text(f, 'ThD', '137 days to Akya Day · Apr 13, 2027', 34, 416, 320, 22, { fontSize: 12.5, fill: t.text });

  // Upcoming Sabbath & Holidays
  text(f, 'UpH', 'UPCOMING SABBATH & HOLIDAYS', 22, 476, 260, 18, { fontSize: 11, fontStyle: 'Bold', letterSpacing: '1', fill: t.text3 });
  rect(f, 'UpC', 16, 502, 361, 128, { fill: t.surface, cornerRadius: 20, stroke: t.border, strokeWeight: 1 });
  const ups = [
    ['Nov 28 (Sat)', 'အဖိတ်နေ့ · Sabbath Eve', t.teal],
    ['Nov 29 (Sun)', 'ဥပုသ်နေ့ · 8th Waning Sabbath', t.gold],
    ['Dec 06 (Sun)', 'တန်ဆောင်မုန်း လကွယ် · New Moon', t.indigo],
  ];
  ups.forEach(([dt, lbl, col], i) => {
    const y = 516 + i * 38;
    ellipse(f, 'UD ' + i, 34, y + 6, 8, 8, { fill: col });
    text(f, 'UL ' + i, lbl, 52, y - 1, 210, 22, { fontSize: 12, fontStyle: 'Medium', fill: t.text });
    text(f, 'UT ' + i, dt, 264, y, 96, 20, { fontSize: 11, textAlign: 'right', fill: t.text2 });
  });

  // Daily Baydin Card
  rect(f, 'BD', 16, 646, 361, 102, { fill: t.surface, cornerRadius: 20, stroke: t.border, strokeWeight: 1 });
  text(f, 'BDT', 'Today’s Almanac & Baydin', 34, 660, 240, 22, { fontSize: 13.5, fontStyle: 'Bold', fill: t.text });
  pill(f, 'ရက်ရာဇာ', 34, 694, 96, 30, t.goldSoft, t.gold, 12);
  pill(f, 'မဟာဘုတ် · ရာဇာ', 140, 694, 134, 30, t.subtle, t.text, 11.5);
  pill(f, 'မြင်းနှစ်', 284, 694, 76, 30, t.subtle, t.text2, 11.5);

  drawIOSChrome(f, t, 1);
}

// iOS Converter & Baydin Tab (Dark)
{
  const t = THEME.dark;
  const f = frame('iOS — Converter & Baydin (Dark)', 1299, 0, 393, 852, {
    fill: t.canvas, cornerRadius: 48, stroke: t.border, strokeWeight: 2,
  });
  text(f, 'CV H', 'Converter & Baydin', 20, 62, 280, 32, { fontSize: 22, fontStyle: 'Bold', fill: t.text });
  text(f, 'CV S', 'ရက်စွဲပြောင်းလဲခြင်း နှင့် ဗေဒင်တွက်ချက်မှု', 20, 96, 300, 24, { fontSize: 12.5, fill: t.text2 });

  // Bidirectional Converter Card
  rect(f, 'CVC', 16, 134, 361, 210, { fill: t.surface, cornerRadius: 22, stroke: t.border, strokeWeight: 1 });
  text(f, 'CVL1', 'GREGORIAN DATE', 34, 152, 160, 18, { fontSize: 10.5, fontStyle: 'Bold', letterSpacing: '1', fill: t.text3 });
  rect(f, 'CVI1', 34, 176, 325, 44, { fill: t.elevated, cornerRadius: 12, stroke: t.indigo, strokeWeight: 1.5 });
  text(f, 'CVI1T', 'January 4, 1948  (Sunday)', 48, 187, 290, 22, { fontSize: 14, fontStyle: 'Bold', fill: t.text });

  text(f, 'CVL2', 'MYANMAR DATE RESULT', 34, 236, 200, 18, { fontSize: 10.5, fontStyle: 'Bold', letterSpacing: '1', fill: t.text3 });
  rect(f, 'CVR', 34, 260, 325, 66, { fill: t.goldSoft, cornerRadius: 14, stroke: t.gold, strokeWeight: 1 });
  text(f, 'CVRT1', 'ပြာသို လပြည့်ကျော် ၉ ရက် · ၁၃၀၉', 48, 268, 296, 26, { fontSize: 14.5, fontStyle: 'Bold', fill: t.gold });
  text(f, 'CVRT2', 'Pyatho 9 Waning, ME 1309 · BE 2491', 48, 298, 296, 20, { fontSize: 11.5, fill: t.text });

  // Birthdate Baydin Calculator Card
  text(f, 'BCH', 'BIRTHDATE BAYDIN · မွေးနေ့ဗေဒင်', 22, 366, 280, 20, { fontSize: 11, fontStyle: 'Bold', letterSpacing: '1', fill: t.text3 });
  rect(f, 'BCC', 16, 394, 361, 352, { fill: t.surface, cornerRadius: 22, stroke: t.border, strokeWeight: 1 });
  const tiles = [
    ['Maharbote', 'အဓိပတိ', 'Leadership & Honor', t.gold],
    ['Myanmar Weekday', 'တနင်္ဂနွေ', 'Garuda (ဂဠုန်)', t.vermilion],
    ['Chinese Zodiac', 'ကြွက်နှစ်', 'Rat · 1948', t.indigo],
    ['Western Zodiac', 'မကာရရာသီ', 'Capricorn', t.teal],
  ];
  tiles.forEach(([k, my, sub, col], i) => {
    const colIdx = i % 2;
    const rowIdx = Math.floor(i / 2);
    const tx = 32 + colIdx * 168;
    const ty = 414 + rowIdx * 116;
    rect(f, 'BT ' + i, tx, ty, 158, 104, { fill: t.elevated, cornerRadius: 16, stroke: t.border, strokeWeight: 1 });
    text(f, 'BTK ' + i, k, tx + 14, ty + 12, 130, 18, { fontSize: 10.5, fill: t.text3 });
    text(f, 'BTM ' + i, my, tx + 14, ty + 36, 130, 28, { fontSize: 16, fontStyle: 'Bold', fill: col });
    text(f, 'BTS ' + i, sub, tx + 14, ty + 70, 130, 20, { fontSize: 11, fill: t.text2 });
  });
  rect(f, 'NumBar', 32, 650, 326, 76, { fill: t.elevated, cornerRadius: 16, stroke: t.border, strokeWeight: 1 });
  text(f, 'NumT', 'Numerology · ဂဏန်းဗေဒင်', 48, 662, 220, 22, { fontSize: 12.5, fontStyle: 'Bold', fill: t.text });
  text(f, 'NumS', 'Digital Root: 4  ·  Myanmar Words: လေး', 48, 690, 290, 22, { fontSize: 12, fill: t.text2 });

  drawIOSChrome(f, t, 2);
}

// iOS Settings Tab (Dark)
{
  const t = THEME.dark;
  const f = frame('iOS — Settings Tab (Dark)', 1732, 0, 393, 852, {
    fill: t.canvas, cornerRadius: 48, stroke: t.border, strokeWeight: 2,
  });
  text(f, 'ST H', 'Settings', 20, 62, 200, 32, { fontSize: 24, fontStyle: 'Bold', fill: t.text });

  const groups = [
    {
      title: 'LANGUAGE & DISPLAY', y: 116, rows: [
        ['App Language', 'မြန်မာ (Myanmar)'],
        ['Numerals', 'မြန်မာ (၁၂၃)'],
        ['Theme', 'System (Adaptive)'],
      ]
    },
    {
      title: 'APPLE CALENDAR (EVENTKIT)', y: 310, rows: [
        ['Overlay Apple Events', 'ON'],
        ['Visible Calendars', 'Work, Personal (2)'],
      ]
    },
    {
      title: 'SABBATH & HOLIDAY REMINDERS', y: 460, rows: [
        ['Sabbath Eve (အဖိတ်နေ့)', '7:00 PM'],
        ['Sabbath Day (ဥပုသ်နေ့)', '7:00 AM'],
        ['Public Holidays & Thingyan', 'ON'],
      ]
    }
  ];

  groups.forEach((g) => {
    text(f, 'SG ' + g.title, g.title, 24, g.y, 300, 18, { fontSize: 11, fontStyle: 'Bold', letterSpacing: '1', fill: t.text3 });
    const h = g.rows.length * 48;
    rect(f, 'SGB ' + g.title, 16, g.y + 24, 361, h, { fill: t.surface, cornerRadius: 18, stroke: t.border, strokeWeight: 1 });
    g.rows.forEach(([k, v], i) => {
      const ry = g.y + 24 + i * 48;
      text(f, 'SRK ' + k, k, 32, ry + 13, 174, 24, { fontSize: 13, fill: t.text });
      if (v === 'ON') {
        rect(f, 'Tog ' + k, 316, ry + 11, 44, 26, { fill: '#30D158', cornerRadius: 13 });
        ellipse(f, 'TogK ' + k, 336, ry + 13, 22, 22, { fill: '#FFFFFF' });
      } else {
        text(f, 'SRV ' + k, v, 214, ry + 13, 146, 24, { fontSize: 12.5, textAlign: 'right', fill: t.text2 });
      }
      if (i < g.rows.length - 1) line(f, 'SRL ' + k, 32, ry + 47, 329, t.border, 1);
    });
  });

  text(f, 'Ver', 'MyCal v1.0 · Offline-first · Zero Tracking', 16, 710, 361, 20, { fontSize: 11.5, textAlign: 'center', fill: t.text3 });
  drawIOSChrome(f, t, 3);
}

// iOS Widgets & Quick Add Sheet
const iosExtra = frame('iOS — Home, Lock Screen Widgets & Quick Add', 2165, 0, 820, 852, {
  fill: '#0E0F12', cornerRadius: 28, stroke: '#2E3340', strokeWeight: 1.5,
});
text(iosExtra, 'IE T', 'iOS Home Screen & Lock Screen Widgets + Quick Add Sheet', 32, 28, 700, 28, { fontSize: 18, fontStyle: 'Bold', fill: '#F5F6F8' });

// Lock Screen Preview
rect(iosExtra, 'LS Frame', 32, 76, 360, 320, { fill: '#141720', cornerRadius: 32, stroke: '#2E3340', strokeWeight: 1.5 });
text(iosExtra, 'LS Inline', 'တန်ဆောင်မုန်း ၆ · အဖိတ် မနက်ဖြန်', 52, 102, 320, 24, { fontSize: 13, fontStyle: 'Medium', textAlign: 'center', fill: '#F2C94C' });
text(iosExtra, 'LS Clock', '9:41', 52, 128, 320, 76, { fontSize: 68, fontStyle: 'Bold', textAlign: 'center', fill: '#F5F6F8' });

// Lock Screen Circular + Rectangular
ellipse(iosExtra, 'LS Circ', 58, 226, 62, 62, { fill: '#1E2230', stroke: '#F2C94C', strokeWeight: 2 });
text(iosExtra, 'LS CircT', '၆', 58, 242, 62, 28, { fontSize: 20, fontStyle: 'Bold', textAlign: 'center', fill: '#F2C94C' });

rect(iosExtra, 'LS Rect', 136, 226, 230, 62, { fill: '#1E2230', cornerRadius: 16, stroke: '#383E4F', strokeWeight: 1 });
text(iosExtra, 'LS Rect1', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆', 150, 234, 204, 24, { fontSize: 12.5, fontStyle: 'Bold', fill: '#F5F6F8' });
text(iosExtra, 'LS Rect2', 'BE 2570 · Tomorrow အဖိတ်', 150, 260, 204, 20, { fontSize: 11, fill: '#2DD4BF' });
text(iosExtra, 'LS Cap', 'Lock Screen: Inline · Circular · Rectangular', 52, 344, 320, 20, { fontSize: 11.5, textAlign: 'center', fill: '#A1A6B5' });

// Home Screen Widgets (Small + Medium)
rect(iosExtra, 'HS Small', 32, 420, 170, 170, { fill: '#17191F', cornerRadius: 28, stroke: '#2E3340', strokeWeight: 1 });
drawMoon(iosExtra, 'waning', 50, 438, 28, THEME.dark);
text(iosExtra, 'HSS G', '27', 124, 436, 60, 32, { fontSize: 26, fontStyle: 'Bold', textAlign: 'right', fill: '#F5F6F8' });
text(iosExtra, 'HSS M', 'တန်ဆောင်မုန်း', 50, 486, 134, 24, { fontSize: 13, fontStyle: 'Bold', fill: '#F2C94C' });
text(iosExtra, 'HSS F', 'လပြည့်ကျော် ၆', 50, 514, 134, 22, { fontSize: 12, fill: '#F5F6F8' });
text(iosExtra, 'HSS Y', '၁၃၈၈ · BE ၂၅၇၀', 50, 544, 134, 20, { fontSize: 10.5, fill: '#A1A6B5' });

rect(iosExtra, 'HS Med', 32, 610, 360, 170, { fill: '#17191F', cornerRadius: 28, stroke: '#2E3340', strokeWeight: 1 });
drawMoon(iosExtra, 'full', 52, 630, 36, THEME.dark);
text(iosExtra, 'HSM1', 'တန်ဆောင်မုန်း လပြည့်နေ့', 100, 628, 270, 26, { fontSize: 14.5, fontStyle: 'Bold', fill: '#F2C94C' });
text(iosExtra, 'HSM2', 'Sat, Nov 21 · Public Holiday & Sabbath', 100, 656, 270, 20, { fontSize: 11.5, fill: '#FF5A4E' });
pill(iosExtra, 'တန်ဆောင်တိုင်ပွဲတော်', 52, 696, 160, 28, '#2E1818', '#FF5A4E', 11);
pill(iosExtra, 'ဥပုသ်နေ့', 222, 696, 96, 28, '#2C2514', '#F2C94C', 11);
text(iosExtra, 'HSM3', 'Myanmar Year 1388 · Buddhist Era 2570', 52, 738, 320, 20, { fontSize: 11.5, fill: '#A1A6B5' });

// iOS Quick Add Event Sheet
rect(iosExtra, 'IQA', 420, 76, 368, 514, { fill: '#17191F', cornerRadius: 32, stroke: '#383E4F', strokeWeight: 1.5 });
rect(iosExtra, 'IQA Grab', 584, 88, 40, 5, { fill: '#4A5062', cornerRadius: 3 });
text(iosExtra, 'IQA Can', 'Cancel', 442, 108, 70, 22, { fontSize: 14, fill: '#A1A6B5' });
text(iosExtra, 'IQA Tit', 'New Event', 534, 108, 140, 22, { fontSize: 15, fontStyle: 'Bold', textAlign: 'center', fill: '#F5F6F8' });
text(iosExtra, 'IQA Add', 'Add', 706, 108, 60, 22, { fontSize: 14, fontStyle: 'Bold', textAlign: 'right', fill: '#818CF8' });

rect(iosExtra, 'IQA F1', 440, 152, 328, 48, { fill: '#20232B', cornerRadius: 14, stroke: '#2E3340', strokeWeight: 1 });
text(iosExtra, 'IQA F1T', 'Full Moon Pagoda Visit', 456, 165, 296, 22, { fontSize: 14, fill: '#F5F6F8' });

rect(iosExtra, 'IQA F2', 440, 216, 328, 104, { fill: '#20232B', cornerRadius: 14, stroke: '#2E3340', strokeWeight: 1 });
text(iosExtra, 'IQA F2A', 'Date', 456, 232, 80, 20, { fontSize: 13, fill: '#A1A6B5' });
text(iosExtra, 'IQA F2AV', 'Nov 29, 2026', 580, 232, 172, 20, { fontSize: 13, fontStyle: 'Bold', textAlign: 'right', fill: '#F5F6F8' });
line(iosExtra, 'IQA F2L', 456, 268, 296, '#2E3340', 1);
text(iosExtra, 'IQA F2B', 'Myanmar', 456, 282, 80, 20, { fontSize: 13, fill: '#A1A6B5' });
text(iosExtra, 'IQA F2BV', 'တန်ဆောင်မုန်း ဆုတ် ၈ · ဥပုသ်', 536, 280, 216, 24, { fontSize: 12, textAlign: 'right', fill: '#F2C94C' });

rect(iosExtra, 'IQA F3', 440, 336, 328, 52, { fill: '#20232B', cornerRadius: 14, stroke: '#2E3340', strokeWeight: 1 });
ellipse(iosExtra, 'IQA CD', 456, 357, 10, 10, { fill: '#2DD4BF' });
text(iosExtra, 'IQA CT', 'Personal (iCloud Calendar)', 476, 352, 250, 22, { fontSize: 13, fill: '#F5F6F8' });


// =========================================================================
// PAGE 4: 04 watchOS (Apple Watch 205×251 + Complications)
// =========================================================================
addPage('04 watchOS', '#060709');

// Watch 1: Today
const w1 = frame('watchOS — 01 Today', 0, 0, 205, 251, {
  fill: '#000000', cornerRadius: 46, stroke: '#2E3340', strokeWeight: 2,
});
text(w1, 'W1 Time', '9:41', 120, 14, 64, 18, { fontSize: 13, fontStyle: 'Bold', textAlign: 'right', fill: '#A1A6B5' });
text(w1, 'W1 App', 'MyCal', 20, 14, 70, 18, { fontSize: 13, fontStyle: 'Bold', fill: '#F2C94C' });
drawMoon(w1, 'waning', 80, 44, 44, THEME.dark);
text(w1, 'W1 M', 'တန်ဆောင်မုန်း', 12, 98, 181, 26, { fontSize: 15, fontStyle: 'Bold', textAlign: 'center', fill: '#F5F6F8' });
text(w1, 'W1 D', 'လပြည့်ကျော် ၆ ရက်', 12, 126, 181, 24, { fontSize: 13.5, fontStyle: 'Medium', textAlign: 'center', fill: '#F2C94C' });
text(w1, 'W1 Y', '၁၃၈၈ · BE ၂၅၇၀', 12, 156, 181, 20, { fontSize: 11.5, textAlign: 'center', fill: '#A1A6B5' });
pill(w1, 'အဖိတ် မနက်ဖြန်', 28, 190, 149, 28, '#132A29', '#2DD4BF', 11);

// Watch 2: Upcoming Sabbath & Full Moon
const w2 = frame('watchOS — 02 Upcoming', 245, 0, 205, 251, {
  fill: '#000000', cornerRadius: 46, stroke: '#2E3340', strokeWeight: 2,
});
text(w2, 'W2 H', 'Upcoming', 20, 14, 100, 18, { fontSize: 13, fontStyle: 'Bold', fill: '#818CF8' });
text(w2, 'W2 T', '9:41', 120, 14, 64, 18, { fontSize: 13, fontStyle: 'Bold', textAlign: 'right', fill: '#A1A6B5' });
const wUps = [
  ['Nov 29', 'ဥပုသ်နေ့', '#2C2514', '#F2C94C'],
  ['Dec 06', 'လကွယ်နေ့', '#1D1F33', '#818CF8'],
  ['Dec 21', 'နတ်တော်လပြည့်', '#2E1818', '#FF5A4E'],
];
wUps.forEach(([dt, lbl, bg, fg], i) => {
  const y = 48 + i * 62;
  rect(w2, 'WU ' + i, 14, y, 177, 54, { fill: bg, cornerRadius: 16 });
  text(w2, 'WUL ' + i, lbl, 24, y + 7, 156, 22, { fontSize: 12.5, fontStyle: 'Bold', fill: fg });
  text(w2, 'WUD ' + i, dt, 24, y + 31, 156, 18, { fontSize: 11, fill: '#F5F6F8' });
});

// Watch 3: Thingyan Countdown
const w3 = frame('watchOS — 03 Thingyan', 490, 0, 205, 251, {
  fill: '#000000', cornerRadius: 46, stroke: '#2E3340', strokeWeight: 2,
});
text(w3, 'W3 H', 'Thingyan', 20, 14, 100, 18, { fontSize: 13, fontStyle: 'Bold', fill: '#FF5A4E' });
text(w3, 'W3 T', '9:41', 120, 14, 64, 18, { fontSize: 13, fontStyle: 'Bold', textAlign: 'right', fill: '#A1A6B5' });
ellipse(w3, 'W3 Ring', 48, 48, 108, 108, { fill: '#1D1112', stroke: '#FF5A4E', strokeWeight: 5 });
text(w3, 'W3 Num', '137', 48, 76, 108, 36, { fontSize: 30, fontStyle: 'Bold', textAlign: 'center', fill: '#F5F6F8' });
text(w3, 'W3 Days', 'DAYS', 48, 114, 108, 18, { fontSize: 10.5, fontStyle: 'Bold', textAlign: 'center', fill: '#FF5A4E' });
text(w3, 'W3 My', 'သင်္ကြန် ၁၃၈၉', 12, 168, 181, 24, { fontSize: 13.5, fontStyle: 'Bold', textAlign: 'center', fill: '#F2C94C' });
text(w3, 'W3 Sub', 'Akya: Apr 13, 2027', 12, 198, 181, 20, { fontSize: 11, textAlign: 'center', fill: '#A1A6B5' });

// Watch 4: Complications Showcase
const w4 = frame('watchOS — Complications Sheet', 735, 0, 560, 340, {
  fill: '#0E0F12', cornerRadius: 24, stroke: '#2E3340', strokeWeight: 1.5,
});
text(w4, 'WC Title', 'Apple Watch Complications (WidgetKit)', 28, 24, 420, 26, { fontSize: 16, fontStyle: 'Bold', fill: '#F5F6F8' });

// Circular
rect(w4, 'WCC Card', 28, 70, 154, 116, { fill: '#17191F', cornerRadius: 18, stroke: '#2E3340', strokeWeight: 1 });
ellipse(w4, 'WCC Ring', 76, 84, 58, 58, { fill: '#000000', stroke: '#F2C94C', strokeWeight: 3 });
text(w4, 'WCC N', '၆', 76, 98, 58, 28, { fontSize: 20, fontStyle: 'Bold', textAlign: 'center', fill: '#F2C94C' });
text(w4, 'WCC L', 'Accessory Circular', 28, 154, 154, 20, { fontSize: 11, textAlign: 'center', fill: '#A1A6B5' });

// Corner
rect(w4, 'WCK Card', 200, 70, 154, 116, { fill: '#17191F', cornerRadius: 18, stroke: '#2E3340', strokeWeight: 1 });
drawMoon(w4, 'waning', 260, 88, 34, THEME.dark);
text(w4, 'WCK T', 'တန်ဆောင် ၆', 208, 128, 138, 20, { fontSize: 10.5, fontStyle: 'Bold', textAlign: 'center', fill: '#F2C94C' });
text(w4, 'WCK L', 'Accessory Corner', 200, 154, 154, 20, { fontSize: 11, textAlign: 'center', fill: '#A1A6B5' });

// Inline
rect(w4, 'WCI Card', 372, 70, 160, 116, { fill: '#17191F', cornerRadius: 18, stroke: '#2E3340', strokeWeight: 1 });
rect(w4, 'WCI Pill', 384, 102, 136, 30, { fill: '#000000', cornerRadius: 15, stroke: '#383E4F', strokeWeight: 1 });
text(w4, 'WCI T', 'တန်ဆောင် ၆ · ၁၃၈၈', 388, 106, 128, 22, { fontSize: 10.5, fontStyle: 'Medium', textAlign: 'center', fill: '#F5F6F8' });
text(w4, 'WCI L', 'Accessory Inline', 372, 154, 160, 20, { fontSize: 11, textAlign: 'center', fill: '#A1A6B5' });

// Rectangular
rect(w4, 'WCR Card', 28, 206, 504, 106, { fill: '#17191F', cornerRadius: 18, stroke: '#2E3340', strokeWeight: 1 });
rect(w4, 'WCR Face', 48, 222, 260, 74, { fill: '#000000', cornerRadius: 16, stroke: '#383E4F', strokeWeight: 1 });
drawMoon(w4, 'waning', 62, 240, 32, THEME.dark);
text(w4, 'WCR1', 'တန်ဆောင်မုန်း လပြည့်ကျော် ၆', 104, 232, 194, 24, { fontSize: 12, fontStyle: 'Bold', fill: '#F5F6F8' });
text(w4, 'WCR2', 'BE 2570 · အဖိတ် မနက်ဖြန်', 104, 260, 194, 20, { fontSize: 11, fill: '#2DD4BF' });
text(w4, 'WCR L', 'Accessory Rectangular', 328, 242, 180, 22, { fontSize: 13, fontStyle: 'Bold', fill: '#F5F6F8' });
text(w4, 'WCR S', 'Primary Watch Face & Smart Stack card', 328, 266, 190, 20, { fontSize: 11, fill: '#A1A6B5' });

const outJson = path.resolve('projects/life/mycal-apple/design/commands.json');
fs.writeFileSync(outJson, JSON.stringify(cmds, null, 2));
console.log('Generated', cmds.length, 'FigCraft commands ->', outJson);
