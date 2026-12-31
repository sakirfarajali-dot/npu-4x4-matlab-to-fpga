# karte.py
# Malt eine Landkarte vom Chip: Welcher Teil der NPU sitzt wo?
# Start im Ordner 06_Layout_NPU:   python3 karte.py runs/npu
# Danach öffnen:                   open karte_npu.html

import collections, glob, json, os, re, sys

# Die Webseite. Das Programm selbst beginnt darunter, bei Punkt 1.
SEITE = r'''<!doctype html>
<html lang="de"><meta charset="utf-8"><title>Landkarte deiner NPU</title>
<style>
body { margin: 0; display: flex; height: 100vh; background: #0b1020; color: #e8ecf5; font: 15px/1.45 -apple-system, system-ui, sans-serif }
#bild { flex: 1; min-width: 0 } canvas { display: block; cursor: grab }
#tafel { width: 290px; box-sizing: border-box; padding: 20px; overflow: auto; background: #121a30 }
h1 { font-size: 19px; margin: 0 } p { margin: 12px 0; color: #b9c4dc } #lauf { margin: 0 } b { color: #fff }
#macs { display: grid; grid-template-columns: repeat(4, 1fr); gap: 4px; margin-bottom: 8px }
button { font: inherit; border: 2px solid transparent; border-radius: 6px; padding: 4px 8px; cursor: pointer; color: #0b1020 }
#rest button { display: block; width: 100%; text-align: left; margin-top: 4px }
button.an { border-color: #fff } #info { min-height: 88px }
input { font: inherit; width: 100%; margin-top: 12px; box-sizing: border-box; padding: 7px 8px; border-radius: 6px; border: 1px solid #8fa3c8; background: #0b1020; color: #fff }
</style>
<div id="bild"><canvas id="c"></canvas></div>
<div id="tafel"><h1>Deine NPU von oben</h1><p id="lauf"></p><p id="info"></p><div id="macs"></div><div id="rest"></div>
<input id="suche" placeholder="Register suchen: acc[0][0][0]">
<p>Klick auf einen Teil: hervorheben. Mausrad oder zwei Finger: vergrößern. Ziehen: verschieben. Doppelklick: ganzer Chip.</p></div>
<script>
const D = /*DATEN*/;
const FARBEN = ['#4a86ee', '#6a9df3', '#8fb6f7', '#b4cffb', '#17a882', '#40bf9a', '#6fd0b3', '#a3e3d0',
  '#8a72e6', '#a08bec', '#b9a8f3', '#d3c8f9', '#d3558f', '#df76a5', '#e997bd', '#f3bcd5',
  '#f2a33a', '#f7c98a', '#f5dc55', '#d7dee8', '#ff6a5e', '#7f8ba6', '#ffffff'];
const ARTEN = [['df', 'Flipflop'], ['buf', 'Verstärker'], ['inv', 'Inverter'], ['mux', 'Umschalter'], ['maj', 'Übertrag beim Addieren'],
  ['xnor', 'XNOR-Gatter'], ['xor', 'XOR-Gatter'], ['nand', 'NAND-Gatter'], ['nor', 'NOR-Gatter'], ['and', 'UND-Gatter'], ['or', 'ODER-Gatter']];
const art = t => (ARTEN.find(a => t.includes(a[0])) || ['', 'Gatter'])[1];
const c = document.getElementById('c'), g = c.getContext('2d'), info = document.getElementById('info');
const [, , BREITE, HOEHE] = D.chip, REIHE = 2.72;
let s = 1, dx = 0, dy = 0, wahl = null, zelle = null, ziel = null, zieht = null;

const anzahl = D.namen.map(() => 0), flaeche = D.namen.map(() => 0), reihen = {};
for (const z of D.zellen) {
  anzahl[z[3]]++; flaeche[z[3]] += z[2] * REIHE;
  (reihen[Math.round(z[1] / REIHE)] ||= []).push(z);
}
const alles = flaeche.reduce((a, b) => a + b, 0), zahl = v => Math.round(v).toLocaleString('de-DE');

const knoepfe = D.namen.map((n, i) => {
  const k = document.createElement('button');
  k.textContent = i < 16 ? n.slice(4) : n; k.style.background = FARBEN[i]; k.title = n;
  k.onclick = () => waehle(wahl === i ? null : i);
  document.getElementById(i < 16 ? 'macs' : 'rest').append(k); return k;
});
function waehle(i) { wahl = i; knoepfe.forEach((k, j) => k.classList.toggle('an', j === i)); text(); male(); }
function text() {
  const i = zelle ? zelle[3] : wahl;
  if (i === null) { info.innerHTML = `<b>${zahl(D.zellen.length)} Zellen</b><br>${zahl(alles)} µm² zusammen`; return; }
  info.innerHTML = `<b>${D.namen[i]}</b><br>${zahl(anzahl[i])} Zellen, ${zahl(flaeche[i])} µm²<br>` +
    (zelle ? `${art(zelle[4])} ${zelle[4]}${zelle[5] ? '<br>Register ' + zelle[5] : ''}` : `${(100 * flaeche[i] / alles).toFixed(1).replace('.', ',')} % aller Zellen`);
}
const X = x => dx + x * s, Y = y => dy + (HOEHE - y) * s;
function ganz() {
  const b = c.clientWidth, h = c.clientHeight; s = Math.min(b / BREITE, h / HOEHE) * 0.95;
  dx = (b - BREITE * s) / 2; dy = (h - HOEHE * s) / 2;
}
function male() {
  const p = devicePixelRatio || 1; g.setTransform(p, 0, 0, p, 0, 0);
  g.fillStyle = '#0b1020'; g.fillRect(0, 0, c.clientWidth, c.clientHeight);
  g.fillStyle = '#121a30'; g.fillRect(X(0), Y(HOEHE), BREITE * s, HOEHE * s);
  g.strokeStyle = '#8fa3c8'; g.lineWidth = 1; g.strokeRect(X(0), Y(HOEHE), BREITE * s, HOEHE * s);
  g.textAlign = 'center'; g.textBaseline = 'middle';
  for (const [x, y, b, h, n] of D.speicher) {
    g.fillStyle = '#26324f'; g.fillRect(X(x), Y(y + h), b * s, h * s); g.strokeRect(X(x), Y(y + h), b * s, h * s);
    g.fillStyle = '#e8ecf5'; g.font = `600 ${Math.max(12, 34 * s)}px system-ui`; g.fillText(n, X(x + b / 2), Y(y + h / 2));
  }
  const h = REIHE * s, nah = h > 12;
  for (const z of D.zellen) {
    const x = X(z[0]), y = Y(z[1] + REIHE), b = z[2] * s;
    if (x > c.clientWidth || y > c.clientHeight || x + b < 0 || y + h < 0) continue;
    g.globalAlpha = wahl === null || wahl === z[3] ? 1 : 0.13; g.fillStyle = FARBEN[z[3]];
    g.fillRect(x, y, Math.max(b - (nah ? 1 : 0), 0.7), Math.max(h - (nah ? 1 : 0), 0.7));
    if (nah) { g.fillStyle = '#0b1020'; g.font = `${Math.min(13, h * 0.45)}px system-ui`; const t = z[5] || z[4]; if (g.measureText(t).width < b - 4) g.fillText(t, x + b / 2, y + h / 2); }
  }
  g.globalAlpha = 1;
  g.strokeStyle = '#fff'; g.lineWidth = 2;
  for (const z of [zelle, ziel]) if (z) g.strokeRect(X(z[0]), Y(z[1] + REIHE), z[2] * s, h);
}
function suche(e) {
  const x = (e.offsetX - dx) / s, y = HOEHE - (e.offsetY - dy) / s;
  for (const r of [Math.floor(y / REIHE), Math.ceil(y / REIHE)])
    for (const z of reihen[r] || []) if (x >= z[0] && x < z[0] + z[2] && y >= z[1] && y < z[1] + REIHE) return z;
  return null;
}
c.onmousedown = e => zieht = { x: e.offsetX, y: e.offsetY, dx, dy, weit: false };
c.onmousemove = e => {
  if (zieht) {
    const a = e.offsetX - zieht.x, b = e.offsetY - zieht.y;
    if (Math.hypot(a, b) > 4) zieht.weit = true;
    if (zieht.weit) { dx = zieht.dx + a; dy = zieht.dy + b; male(); }
    return;
  }
  const z = suche(e); if (z !== zelle) { zelle = z; text(); male(); }
};
c.onmouseup = e => { const weit = zieht && zieht.weit; zieht = null; if (!weit) { const z = suche(e); waehle(z && z[3] !== wahl ? z[3] : null); } };
c.onmouseleave = () => { zieht = null; zelle = null; text(); male(); };
c.ondblclick = () => { ganz(); waehle(null); };
c.onwheel = e => { e.preventDefault(); const f = Math.exp(-e.deltaY * (e.ctrlKey ? 0.01 : 0.002)), n = Math.min(60, Math.max(0.3, s * f)); dx = e.offsetX - (e.offsetX - dx) * n / s; dy = e.offsetY - (e.offsetY - dy) * n / s; s = n; male(); };
function passe() { const r = c.parentElement.getBoundingClientRect(), p = devicePixelRatio || 1; c.style.width = r.width + 'px'; c.style.height = r.height + 'px'; c.width = r.width * p; c.height = r.height * p; ganz(); male(); }
document.getElementById('suche').onchange = e => {
  const name = e.target.value.trim(), z = D.zellen.find(z => z[5] === name);
  if (!z) { info.textContent = 'Nicht gefunden: ' + name; return; }
  s = 8; dx = c.clientWidth / 2 - (z[0] + z[2] / 2) * s; dy = c.clientHeight / 2 - (HOEHE - z[1] - REIHE / 2) * s;
  ziel = zelle = z; waehle(null);
};
document.getElementById('lauf').textContent = 'Lauf: ' + D.lauf;
addEventListener('resize', passe); passe(); text();
</script></html>'''

sys.stdout.reconfigure(encoding='utf-8')
lauf = sys.argv[1].rstrip('/') if len(sys.argv) > 1 else 'runs/npu'
datei_neu = 'karte_' + os.path.basename(lauf) + '.html'
einstellungen = json.load(open(lauf + '/resolved.json'))
netzliste = open(glob.glob(lauf + '/final/nl/*.nl.v')[0]).read()
plan = open(glob.glob(lauf + '/final/def/*.def')[0]).read()

# 1. Wie groß ist jede Zelle? Das steht in den LEF-Dateien.
groesse = {}
for datei in einstellungen['CELL_LEFS'] + [l for m in einstellungen['MACROS'].values() for l in m['lef']]:
    for name, b, h in re.findall(r'MACRO (\S+).*?SIZE\s+([\d.]+)\s+BY\s+([\d.]+)', open(datei).read(), re.S):
        groesse[name] = (float(b), float(h))

# 2. Wo sitzt jede Zelle? Das steht in der DEF-Datei, in Tausendstel µm.
ort = {}
liste = plan[plan.index('\nCOMPONENTS'):plan.index('\nEND COMPONENTS')]
for name, typ, x, y in re.findall(r'^\s+- (\S+) (\S+).*?\+ (?:PLACED|FIXED) \( (-?\d+) (-?\d+) \)', liste, re.M):
    ort[name.replace('\\', '')] = (typ, int(x) / 1000, int(y) / 1000)

# 3. Was ist womit verbunden? Das steht in der Netzliste.
AUSGAENGE = {'X', 'Y', 'Q', 'Q_N', 'COUT', 'SUM', 'HI', 'LO'}
NICHT_DATEN = {'RESET_B', 'SET_B', 'VPWR', 'VGND', 'VPB', 'VNB'}
treibt = collections.defaultdict(list)      # Zelle -> ihre Ausgangsdrähte
liest = collections.defaultdict(list)       # Draht -> Zellen, die ihn lesen
register = {}                               # Flipflop -> Name aus deinem Code
for typ, name, pins in re.findall(r'^\s*(sky130_\w+) (\\\S+ |\S+) \((.*?)\);', netzliste, re.S | re.M):
    name = name.strip().replace('\\', '')
    for pin, draht in re.findall(r'\.(\w+)\(([^()]*)\)', pins):
        draht = draht.strip().lstrip('\\')
        if not draht:
            continue
        if pin in AUSGAENGE:
            treibt[name].append(draht)
            if '__df' in typ or '__edf' in typ:
                register[name] = draht
        elif pin in ('CLK', 'clk0', 'clk1'):
            liest[draht].append('TAKT')
        elif pin not in NICHT_DATEN and 'sram' not in typ:
            liest[draht].append(name)
for f, draht in register.items():           # Register direkt vor einem Ausgang vom Chip
    if draht.startswith('net'):
        register[f] = treibt[liest[draht][0]][0]


# 4. Zu welchem Teil gehört ein Flipflop? Sein Name verrät es.
FELDER = {'acc': (4, 32), 'a_draht': (5, 8), 'b_draht': (4, 8), 'a_links': (8,), 'b_oben': (8,),
          'a_treppe': (8,), 'b_treppe': (8,)}


def name_im_code(r):                        # aus acc[165] wird acc[1][1][5]
    m = re.search(r'(\w+)\[(\d+)\]$', r)
    if not m or m[1] not in FELDER:
        return r.split('.')[-1]
    k, stellen = int(m[2]), []
    for g in reversed(FELDER[m[1]]):
        stellen.insert(0, k % g)
        k //= g
    return m[1] + ''.join('[%d]' % x for x in [k] + stellen)


def teil_von(r):
    m = re.match(r'(acc|a_draht|b_draht)\[(\d)\]\[(\d)\]', name_im_code(r))
    if m:
        i, j = int(m[2]), int(m[3])
        if m[1] == 'a_draht':
            j -= 1                          # a_out von Zelle j ist der Draht j+1
        if m[1] == 'b_draht':
            i -= 1                          # b_out von Zelle i ist der Draht i+1
        return 'MAC %d,%d' % (i, j)
    if 'quantizer.ein' in r:
        return 'Auswahl und ReLU'
    if 'quantizer' in r:
        return 'Quantizer'
    if 'output_buffer' in r or 'ergebnis' in r:
        return 'Output Buffer'
    if re.search(r'controller|\.k\[|platz|gueltig|fehler', r) and 'eingabe' not in r:
        return 'Controller'
    return 'Eingabe und Treppe'


# 5. Gatter haben keinen Namen mehr. Ein Gatter gehört zu dem Teil, dessen Flipflops es füttert.
bit = {f: 1 << i for i, f in enumerate(register)}
maske = collections.defaultdict(int)
for f, r in register.items():
    maske[teil_von(r)] |= bit[f]
bit['TAKT'] = 1 << len(register)              # zählt wie ein Flipflop, für den Taktbaum
maske['Taktbaum'] = bit['TAKT']
merk = {}


def ziele(zelle):                           # alle Flipflops, die diese Zelle erreicht
    if zelle not in merk:
        merk[zelle] = 0
        for draht in treibt[zelle]:
            for k in liest[draht]:
                merk[zelle] |= bit[k] if k in bit else ziele(k)
    return merk[zelle]


sys.setrecursionlimit(10000)
teil = {f: teil_von(r) for f, r in register.items()}
for zelle in list(treibt):
    if zelle not in teil:
        menge = ziele(zelle)
        treffer = {t: bin(menge & m).count('1') for t, m in maske.items() if menge & m}
        if not treffer:
            teil[zelle] = 'Verstärker'
            continue
        t = max(treffer, key=treffer.get)
        if treffer[t] < sum(treffer.values()) / 2:
            t = 'Controller'                # füttert viele Teile, zum Beispiel clear
        if t == 'Output Buffer' and treffer[t] > 8:
            t = 'Quantizer'                 # schieben und begrenzen
        teil[zelle] = t

# 6. Alles in eine Webseite schreiben.
namen = ['MAC %d,%d' % (i, j) for i in range(4) for j in range(4)] + [
    'Quantizer', 'Auswahl und ReLU', 'Output Buffer', 'Eingabe und Treppe', 'Controller', 'Verstärker', 'Taktbaum']
zellen, speicher = [], []
for name, (typ, x, y) in ort.items():
    b, h = groesse[typ]
    if 'sram' in typ:
        speicher.append([x, y, b, h, 'Weight Buffer' if 'weight' in name else 'Input Buffer'])
    elif name in teil:
        zellen.append([x, y, b, namen.index(teil[name]), typ.split('__')[1], name_im_code(register.get(name, ''))])
daten = {'lauf': os.path.basename(lauf), 'chip': [float(v) for v in einstellungen['DIE_AREA']], 'namen': namen, 'zellen': zellen, 'speicher': speicher}
open(datei_neu, 'w', encoding='utf-8').write(SEITE.replace('/*DATEN*/', json.dumps(daten, separators=(',', ':'))))

print('%d Zellen, davon %d Flipflops' % (len(zellen), len(register)))
for i, n in enumerate(namen):
    f = [z[2] * 2.72 for z in zellen if z[3] == i]
    print('%-20s %5d Zellen %8.0f µm²' % (n, len(f), sum(f)))
print(datei_neu + ' ist fertig.')
