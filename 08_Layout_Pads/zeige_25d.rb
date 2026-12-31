# zeige_25d.rb: lädt ein Layout in KLayout und öffnet die 2.5D-Ansicht (Aufruf über zeige_chip.sh 25d)

ordner = ENV["KLAYOUT_SKY130"]
fenster = RBA::MainWindow.instance
fenster.load_layout(ENV["GDS_DATEI"], 1)

ansicht = fenster.current_view
ansicht.load_layer_props(File.join(ordner, "tech", "sky130A.lyp"))
ansicht.max_hier                                    # alles zeigen, auch das Innere der Zellen
ansicht.zoom_fit

# Die Höhen der Ebenen stehen in diesem Skript aus dem sky130-Paket. Es liegt als Kopie in
# ~/.klayout/d25, denn nur dort findet es auch der grüne Pfeil im 2.5D-Fenster.
hoehen = File.join(RBA::Application.instance.klayout_path[0], "d25", "sky130.lyd25")
RBA::Macro.macro_by_path(hoehen).run

