% schreibe_netz.m
% Schreibt ein kleines Netz für tb_npu.sv. Die Gewichte sind noch Zufallszahlen.
% 4 Bilder mit 400 Bildpunkten -> 32 Neuronen mit ReLU -> 12 Neuronen ohne ReLU

rng(1);                                             % immer dieselben Zufallszahlen
bilder = int8(randi([0 127], 4, 400));              % eine Zeile pro Bild
W1     = int8(randi([-128 127], 400, 32));          % eine Spalte pro Neuron
W2     = int8(randi([-128 127], 32, 12));

ordner = fullfile(fileparts(mfilename('fullpath')), '..', '..', '03_SystemVerilog', 'testdaten');
datei  = fopen(fullfile(ordner, 'netz.txt'), 'w');
assert(datei > 0, 'Ordner nicht gefunden');

Y1 = schreibe_schicht(datei, bilder, W1, 1);        % das Ergebnis von Schicht 1
schreibe_schicht(datei, Y1, W2, 0);                 % ist die Eingabe von Schicht 2

fclose(datei);
fprintf('Netz geschrieben\n');


function Y = schreibe_schicht(datei, A, W, relu_an)
% Rechnet eine Schicht mit deinen MATLAB-Bausteinen und schreibt alles in die Datei.

    K       = size(A, 2);
    bloecke = size(W, 2) / 4;                       % 4 Neuronen pro Block

    % Alle Summen ausrechnen
    C = zeros(4, size(W, 2), 'int32');
    for b = 1:bloecke
        spalten = 4*b-3 : 4*b;
        C(:, spalten) = mac_array_4x4(A, W(:, spalten));
    end
    if relu_an
        C = max(C, 0);
    end

    % faktor und schieben so wählen, dass aus der größten Summe 127 wird
    skala    = 127 / double(max(abs(C(:))));
    schieben = min(31, floor(log2(32767 / skala)));
    faktor   = round(skala * 2^schieben);
    Y        = quantizer(C, faktor, schieben);

    % Erst die Einstellungen und Eingaben, dann für jeden Block Gewichte und Ergebnisse
    fprintf(datei, '%d %d %d %d %d\n', K, bloecke, relu_an, faktor, schieben);
    fprintf(datei, '%d %d %d %d\n', A);
    for b = 1:bloecke
        spalten = 4*b-3 : 4*b;
        fprintf(datei, '%d %d %d %d\n', W(:, spalten).');
        fprintf(datei, '%d %d %d %d\n', Y(:, spalten).');
    end
end
