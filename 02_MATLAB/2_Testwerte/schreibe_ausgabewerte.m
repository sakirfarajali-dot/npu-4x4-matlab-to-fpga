% schreibe_ausgabewerte.m
% Schreibt 200 Testfälle für ausgabe.sv. Die richtigen Ergebnisse kommen aus quantizer.m.

rng(1);                                         % immer dieselben Zufallszahlen
skalen = [21307 24; 26214 20; 16384 28];        % drei Paare: faktor, schieben
anzahl = 200;

ordner = fullfile(fileparts(mfilename('fullpath')), '..', '..', '03_SystemVerilog', 'testdaten');
datei  = fopen(fullfile(ordner, 'ausgabewerte.txt'), 'w');
assert(datei > 0, 'Ordner nicht gefunden');

for t = 1:anzahl
    s        = randi(3);                        % eins der drei Paare
    faktor   = skalen(s, 1);
    schieben = skalen(s, 2);
    relu_an  = randi([0 1]);                    % ReLU zufällig an oder aus

    grenze = round(150 * 2^schieben / faktor);  % damit Y auch über 127 kommt
    C = int32(randi([-grenze grenze], 4, 4));   % 16 Summen

    X = C;
    if relu_an
        X = max(C, 0);                          % ReLU
    end
    Y = quantizer(X, faktor, schieben);         % richtige Ergebnisse

    fprintf(datei, '%d %d %d\n', relu_an, faktor, schieben);   % 1 Zeile Einstellungen
    fprintf(datei, '%d %d %d %d\n', C.');                      % 4 Zeilen Summen
    fprintf(datei, '%d %d %d %d\n', Y.');                      % 4 Zeilen Ergebnisse
end

fclose(datei);
fprintf('%d Matrizen geschrieben\n', anzahl);
