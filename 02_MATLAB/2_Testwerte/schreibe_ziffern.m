% schreibe_ziffern.m
% Schreibt dein trainiertes Netz und 100 Testbilder für tb_ziffern.sv.

anzahl = 100;                                       % ein Vielfaches von 4, höchstens 10000

load('netz_int8.mat');
[X, T] = lade_mnist('t10k');

% Was rechnet MATLAB?
Y1 = npu_schicht(X(1:anzahl, :), W1q, 1, faktor1, schieben1);
Y2 = npu_schicht(Y1, W2q, 0, faktor2, schieben2);

ordner = fullfile(fileparts(mfilename('fullpath')), '..', '..', '03_SystemVerilog', 'testdaten');

% Das Netz: pro Schicht eine Zeile Einstellungen, dann die Gewichte Block für Block
datei = fopen(fullfile(ordner, 'gewichte.txt'), 'w');
assert(datei > 0, 'Ordner nicht gefunden');
schreibe_gewichte(datei, W1q, 1, faktor1, schieben1);
schreibe_gewichte(datei, W2q, 0, faktor2, schieben2);
fclose(datei);

% Die Bilder, immer 4 zusammen: 400 Zeilen Bildpunkte, 10 Zeilen Ergebnisse, 1 Zeile Ziffern
datei = fopen(fullfile(ordner, 'bilder.txt'), 'w');
for b = 1:4:anzahl
    fprintf(datei, '%d %d %d %d\n', X(b:b+3, :), Y2(b:b+3, 1:10), T(b:b+3));
end
fclose(datei);
fprintf('Netz und %d Bilder geschrieben\n', anzahl);


function schreibe_gewichte(datei, W, relu_an, faktor, schieben)
    fprintf(datei, '%d %d %d %d %d\n', size(W, 1), size(W, 2) / 4, relu_an, faktor, schieben);
    for b = 1:4:size(W, 2)
        fprintf(datei, '%d %d %d %d\n', W(:, b:b+3).');
    end
end
