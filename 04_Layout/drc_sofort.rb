# drc_sofort.rb: startet die Sky130-Prüfung von selbst (Aufruf über: bash pruefe_drc.sh sofort)
$uhr = RBA::QTimer.new(RBA::Application.instance)
$uhr.singleShot = true
$uhr.timeout { RBA::Macro.macro_by_path(File.join(ENV["KLAYOUT_SKY130"], "macros", "run_drc_full.lydrc")).run }
$uhr.start(1500)                                    # erst warten, bis das Fenster fertig ist
