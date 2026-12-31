# fuelle_kerben.py
# Fuellt zu enge Kerben in Metall 2 (Regel m2.2), aber nur, wenn beide Seiten dieselbe Leitung sind.
# Dann aendert sich die Schaltung nicht. Das Original bleibt erhalten.
# Aufruf in nix-shell: python3 fuelle_kerben.py chip.gds bericht.lyrdb chip_neu.gds
import re, sys
import xml.etree.ElementTree as E
import klayout.db as db

l = db.Layout()
l.read(sys.argv[1])
top, met2, u = l.top_cell(), l.layer(69, 20), l.dbu

# 1. Alle Orte mit m2.2 lesen, die nicht in einem gekauften Pad liegen
orte = []
for i in E.parse(sys.argv[2]).getroot().iter("item"):
    if i.findtext("category").strip("'") == "m2.2" and i.findtext("cell").split(":")[0] == top.name:
        z = [float(q) for q in re.findall(r"-?\d+\.?\d*", i.find("values").findtext("value").split(":", 1)[1])]
        orte.append((sum(z[0::2]) / 4, sum(z[1::2]) / 4))

# 2. Jede Kerbe fuellen: Metall kurz dicker und wieder duenner machen, dann bleibt die Luecke zu
for x, y in orte:
    fenster = db.DBox(x - 2, y - 2, x + 2, y + 2).to_itype(u)
    metall = db.Region(top.begin_shapes_rec_touching(met2, fenster)).merged()
    d = round(0.07 / u)                       # halber Mindestabstand von 0,14 um
    zu = metall.sized(d, 0, 2).sized(-d, 0, 2) + metall.sized(0, d, 2).sized(0, -d, 2)    # erst waagerecht, dann senkrecht
    neu = (zu - metall).merged() & db.Region(db.DBox(x - 0.6, y - 0.8, x + 0.6, y + 0.6).to_itype(u))
    for p in neu.each():
        nachbarn = metall.interacting(db.Region(p)).count()
        if nachbarn != 1:
            print("NICHT gefuellt, zwei verschiedene Leitungen:", p.bbox().to_dtype(u))
            continue
        top.shapes(met2).insert(p)
        print("gefuellt bei", p.bbox().to_dtype(u), "Flaeche", round(p.area() * u * u, 4), "um2")

l.write(sys.argv[3])
