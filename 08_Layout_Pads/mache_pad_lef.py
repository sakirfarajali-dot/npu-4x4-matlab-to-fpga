# mache_pad_lef.py
# Der Router kennt die Pads nur aus der LEF-Datei. In der LEF-Datei vom PDK fehlt an drei
# Stellen Metall, das im echten Pad vorhanden ist. Unsere Leitungen kamen dem zu nahe (DRC-Fehler).
# Dieses Skript schreibt eine korrigierte Kopie: pads.lef. Das PDK bleibt unveraendert.
# Aufruf: python3 mache_pad_lef.py
import glob, os, re

quelle = glob.glob(os.path.expanduser(
    "~/.ciel/ciel/sky130/versions/*/sky130A/libs.ref/sky130_fd_io/lef/sky130_ef_io.lef"))[0]
text = open(quelle).read()

def aendere(zelle, tausch, sperren):
    """tausch: (alt, neu) fuer einen Anschluss; sperren: zusaetzliche verbotene Flaechen"""
    global text
    a = text.index(f"MACRO {zelle}\n")
    e = text.index(f"END {zelle}\n", a)
    block = text[a:e]
    for alt, neu in tausch:
        assert block.count(alt) == 1, (zelle, alt, block.count(alt))
        block = block.replace(alt, neu)
    zeilen = "".join(f"      LAYER {lage} ;\n        RECT {x0:.3f} {y0:.3f} {x1:.3f} {y1:.3f} ;\n"
                     for lage, x0, y0, x1, y1 in sperren)
    assert len(re.findall(r"^\s*OBS\s*$", block, re.M)) == 1, zelle
    block = re.sub(r"^(\s*OBS\s*\n)", lambda m: m[1] + zeilen, block, count=1, flags=re.M)
    text = text[:a] + block + text[e:]

# 1. Signal-Pad: DM[0] wird innen breiter -> nur das vordere Stueck als Anschluss benutzen.
#    Und hinter der Innenkante (ab y = 0.4) hat keine Leitung von uns etwas zu suchen.
aendere("sky130_ef_io__gpiov2_pad",
        [("RECT 49.855 -2.035 50.115 -1.490 ;", "RECT 49.855 -2.035 50.115 -1.895 ;")],
        [("met2", 49.590, -1.755, 50.360, -1.490)] +
        [(lage, 0.0, 0.4, 80.0, 10.0) for lage in ("met1", "met2", "met3")])

# 2. VCCD- und VSSD-Pad: drei schraege Ecken auf met1
for zelle in ("sky130_ef_io__vccd_lvc_clamped_pad", "sky130_ef_io__vssd_lvc_clamped_pad"):
    aendere(zelle, [], [("met1", 16.655, -10.535, 18.655, -8.535),
                        ("met1", 81.935, -10.535, 85.935, -6.535),
                        ("met1", 16.655, -3.015, 18.655, -1.015)])

ziel = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pads.lef")
open(ziel, "w").write(text)
print("geschrieben:", ziel)
