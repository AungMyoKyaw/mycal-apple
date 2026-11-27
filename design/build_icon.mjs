import fs from 'node:fs';
import path from 'node:path';

const cmds = [];
let nextId = 2;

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

cmds.push({ command: 'page.rename', params: { name: 'AppIcon' } });
cmds.push({ command: 'page.setBackground', params: { color: '#0E0F12' } });

// 1024x1024 full-bleed canvas
const root = frame('AppIcon', 0, 0, 1024, 1024, { fill: '#0E0F12' });

// Subtle ambient depth disc
ellipse(root, 'Ambient Disc', 112, 112, 800, 800, { fill: '#17191F' });

// Centered Apple-proportioned calendar card (680x680)
const card = frame('Calendar Card', 172, 172, 680, 680, {
  fill: '#1B1E26',
  cornerRadius: 150,
  stroke: '#2E3340',
  strokeWeight: 4,
}, root);

// Myanmar Vermilion header strip
rect(card, 'Header Strip', 0, 0, 680, 168, { fill: '#E54335' });
rect(card, 'Header Bottom Shadow', 0, 164, 680, 4, { fill: '#B82A1E' });

// Two subtle metallic binding pins
rect(card, 'Pin Left', 200, 56, 36, 68, { fill: '#F5F6F8', cornerRadius: 18 });
rect(card, 'Pin Right', 444, 56, 36, 68, { fill: '#F5F6F8', cornerRadius: 18 });

// Luminous Warm Gold Full Moon orb with soft concentric halo rings
ellipse(card, 'Moon Halo Outer', 160, 224, 360, 360, { fill: '#2C2514' });
ellipse(card, 'Moon Halo Inner', 196, 260, 288, 288, { fill: '#3E331A' });
ellipse(card, 'Full Moon Orb', 232, 296, 216, 216, { fill: '#F2C94C' });

// Minimal lunar phase dot row at bottom
ellipse(card, 'Dot Gold', 276, 608, 24, 24, { fill: '#F2C94C' });
ellipse(card, 'Dot Indigo', 328, 608, 24, 24, { fill: '#818CF8' });
ellipse(card, 'Dot Teal', 380, 608, 24, 24, { fill: '#2DD4BF' });

const outDir = path.dirname(new URL(import.meta.url).pathname);
const scriptPath = path.join(outDir, 'icon_commands.json');
fs.writeFileSync(scriptPath, JSON.stringify(cmds, null, 2));
