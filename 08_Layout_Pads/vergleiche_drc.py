# vergleiche_drc.py
# Trennt die DRC-Meldungen vom ganzen Chip in "kommt von den gekauften Pads" und "kommt von uns".
# Vergleich: drc_nur_pads.lyrdb = dieselbe Pruefung, aber nur mit dem Pad-Ring, ohne eine Leitung von uns.
# Aufruf: python3 vergleiche_drc.py runs/npu2/<Schritt>-klayout-drc/reports/drc.klayout.lyrdb
import collections, os, re, sys
import xml.etree.ElementTree as E

BREITE, HOEHE, PAD = 2730, 2738, 197.965        # Chipgroesse und Tiefe der Pads in Mikrometern

def lade(datei, oberste):
    c = collections.Counter()
    for i in E.parse(datei).getroot().iter("item"):
        zelle = i.find("cell").text.split(":")[0]
        c[(i.find("category").text.strip("'"), "CHIP" if zelle == oberste else zelle,
           " ".join(v.text or "" for v in i.iter("value")))] += int(i.findtext("multiplicity") or 1)
    return c

def im_pad(zelle, wert):
    if zelle != "CHIP":
        return zelle.startswith("sky130_ef_io") or zelle.startswith("sky130_fd_io")
    n = [float(x) for x in re.findall(r"-?\d+\.?\d*", wert.split(":", 1)[-1])]
    return all(min(x, y, BREITE - x, HOEHE - y) < PAD for x, y in zip(n[::2], n[1::2]))

chip = lade(sys.argv[1], "chip_top")
pads = lade(os.path.join(os.path.dirname(os.path.abspath(__file__)), "drc_nur_pads.lyrdb"), "RING")
gleich, rest = chip & pads, chip - pads
# nwell.6 prueft nur Wannen. Im Pad-Bereich haben wir keine Wannen gebaut, also gehoeren sie zu den Pads.
wannen = collections.Counter({k: n for k, n in rest.items() if k[0] == "nwell.6" and im_pad(k[1], k[2])})
unsere = rest - wannen

print(f"Meldungen im ganzen Chip:                 {sum(chip.values())}")
print(f"genau gleich, wenn man nur die Pads prueft: {sum(gleich.values())}")
print(f"Wannen in den gekauften Pads (nwell.6):   {sum(wannen.values())}")
print(f"kommt von uns:                            {sum(unsere.values())}")
for (regel, zelle, wert), n in sorted(unsere.items()):
    print(f"   {n}x {regel:8} {zelle:20} {wert[:110]}")
