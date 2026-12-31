% schreibe_testwerte.m
% Schreibt Testwerte für die Hardware. Die Ergebnisse kommen aus mac_unit.m.

rng(1);                                         % immer dieselben Zufallszahlen
grenzen = [-128 -1 0 1 127];                    % die kritischen Werte von int8
[A, B]  = ndgrid(grenzen);                      % alle 25 Paare daraus

a = int8([A(:); randi([-128 127], 1000, 1)]);   % dazu 1000 Zufallszahlen
b = int8([B(:); randi([-128 127], 1000, 1)]);

ordner = fullfile(fileparts(mfilename('fullpath')), '..', '..', '03_SystemVerilog', 'testdaten');
datei  = fopen(fullfile(ordner, 'testwerte.txt'), 'w');
assert(datei > 0, 'Ordner nicht gefunden');

accumulator = int32(0);
for k = 1:numel(a)
    accumulator = mac_unit(a(k), b(k), accumulator);          % neue Summe
    fprintf(datei, '%d %d %d\n', a(k), b(k), accumulator);    % a, b, Summe
end

fclose(datei);
fprintf('%d Zeilen geschrieben\n', numel(a));