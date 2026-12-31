% schreibe_quantwerte.m
% Schreibt Testwerte für quantizer.sv. Die richtigen Ergebnisse kommen aus quantizer.m.

rng(1);                                         % immer dieselben Zufallszahlen
skalen = [21307 24; 26214 20; 16384 28];        % drei Paare: faktor, schieben

ordner = fullfile(fileparts(mfilename('fullpath')), '..', '..', '03_SystemVerilog', 'testdaten');
datei  = fopen(fullfile(ordner, 'quantwerte.txt'), 'w');
assert(datei > 0, 'Ordner nicht gefunden');

anzahl = 0;
for s = 1:3
    faktor   = skalen(s, 1);
    schieben = skalen(s, 2);
    rand_x   = round(150 * 2^schieben / faktor);     % damit y auch über 127 kommt
    x = int32([intmin('int32') -1 0 1 intmax('int32') randi([-rand_x rand_x], 1, 400)]);

    for k = 1:numel(x)
        y = quantizer(x(k), faktor, schieben);       % richtiges Ergebnis
        fprintf(datei, '%d %d %d %d\n', x(k), faktor, schieben, y);
        anzahl = anzahl + 1;
    end
end

fclose(datei);
fprintf('%d Zeilen geschrieben\n', anzahl);
