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
cmds.push({ command: 'page.setBackground', params: { color: '#151820' } });

// 1024x1024 full-bleed edge-to-edge canvas (Apple OS squircle mask frames it directly)
const root = frame('AppIcon', 0, 0, 1024, 1024, { fill: '#151820' });

// Full-width Myanmar Vermilion header strip
rect(root, 'Header Strip', 0, 0, 1024, 272, { fill: '#E54335' });
rect(root, 'Header Bottom Edge', 0, 266, 1024, 6, { fill: '#B82A1E' });

// Two clean metallic binding pins
rect(root, 'Pin Left', 292, 86, 52, 108, { fill: '#F5F6F8', cornerRadius: 26 });
rect(root, 'Pin Right', 680, 86, 52, 108, { fill: '#F5F6F8', cornerRadius: 26 });

// Bold Warm Gold Full Moon orb with soft concentric halo rings
ellipse(root, 'Moon Halo Outer', 252, 344, 520, 520, { fill: '#262115' });
ellipse(root, 'Moon Halo Inner', 298, 390, 428, 428, { fill: '#3B311A' });
ellipse(root, 'Full Moon Orb', 350, 442, 324, 324, { fill: '#F2C94C' });

// Three crisp semantic phase dots near bottom inside OS squircle safe zone
ellipse(root, 'Dot Gold', 419, 906, 34, 34, { fill: '#F2C94C' });
ellipse(root, 'Dot Indigo', 495, 906, 34, 34, { fill: '#818CF8' });
ellipse(root, 'Dot Teal', 571, 906, 34, 34, { fill: '#2DD4BF' });

const outDir = path.dirname(new URL(import.meta.url).pathname);
const scriptPath = path.join(outDir, 'icon_commands.json');
fs.writeFileSync(scriptPath, JSON.stringify(cmds, null, 2));
