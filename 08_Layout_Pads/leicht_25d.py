# leicht_25d.py: macht aus dem fertigen Chip eine leichte Kopie, nur zum Ansehen in 2.5D
# Weg fallen: leere Fuellzellen und alles unter dem Metall in Pads und SRAMs. Der echte Chip bleibt unveraendert.
import sys
import klayout.db as db

ein, aus = sys.argv[1], sys.argv[2]
l = db.Layout()
l.read(ein)
top = l.top_cell()

# 1. Fuellzellen entfernen
weg = [c.cell_index() for c in l.each_cell()
       if c.name.startswith(("sky130_fd_sc_hd__fill", "sky130_fd_sc_hd__decap", "sky130_fd_sc_hd__tap", "sky130_ef_sc_hd__decap"))]
l.delete_cells(weg)

# 2. In Pads und SRAMs nur die Metall-Ebenen behalten (li1, met1 bis met5)
metall = [l.find_layer(k, 20) for k in (67, 68, 69, 70, 71, 72)]
for c in l.each_cell():
    if c.name.startswith(("sky130_fd_sc_hd", "VIA")) or c.cell_index() == top.cell_index():
        continue
    for k in l.layer_indexes():
        if k not in metall:
            c.shapes(k).clear()

l.write(aus)

# Zaehlen, wie viele Formen zu zeichnen sind
def zaehle(layout):
    n = {}
    def f(c):
        if c.cell_index() not in n:
            n[c.cell_index()] = sum(c.shapes(i).size() for i in layout.layer_indexes()) + \
                sum(i.cell_inst.size() * f(layout.cell(i.cell_index)) for i in c.each_inst())
        return n[c.cell_index()]
    return f(layout.top_cell())
print("Formen in der leichten Kopie:", zaehle(l))
