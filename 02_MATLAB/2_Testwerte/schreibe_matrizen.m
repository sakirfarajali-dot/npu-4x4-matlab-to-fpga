% schreibe_matrizen.m
% Schreibt 200 Matrixpaare für den Rechenkern. Die Ergebnisse kommen aus mac_array_4x4.m.

rng(1);                                     % immer dieselben Zufallszahlen
anzahl = 200;

ordner = fullfile(fileparts(mfilename('fullpath')), '..', '..', '03_SystemVerilog', 'testdaten');
datei  = fopen(fullfile(ordner, 'matrizen.txt'), 'w');
assert(datei > 0, 'Ordner nicht gefunden');

for t = 1:anzahl
    K = randi([1 16]);                      % Anzahl der Zahlenpaare
    A = int8(randi([-128 127], 4, K));
    B = int8(randi([-128 127], K, 4));
    if t == 1                               % härtester Fall: überall -128
        A(:) = -128;
        B(:) = -128;
    end
    C = mac_array_4x4(A, B);                % richtiges Ergebnis

    fprintf(datei, '%d\n', K);
    for k = 1:K                             % Spalte k von A und Zeile k von B
        fprintf(datei, '%d %d %d %d %d %d %d %d\n', A(:,k), B(k,:));
    end
    for i = 1:4                             % 4 Zeilen Ergebnis
        fprintf(datei, '%d %d %d %d\n', C(i,:));
    end
end

fclose(datei);
fprintf('%d Matrizen geschrieben\n', anzahl);