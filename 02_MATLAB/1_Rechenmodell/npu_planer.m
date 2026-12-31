function [takte, auslastung] = npu_planer(N, quantizer, neuronen)
% npu_planer.m
% Rechnet aus, wie viele Takte ein Netz auf einer N x N großen NPU braucht.
% N         = Zeilen und Spalten im Raster, bei uns 4
% quantizer = wie viele Ergebnisse pro Takt fertig werden, bei uns 1
% neuronen  = Eingänge und Neuronen jeder Schicht, bei uns [400 32 10]
%
% Beispiel: npu_planer(4)      unsere NPU, das Ergebnis ist mit der Simulation geprüft
%           npu_planer(8, 2)   ein größeres Raster mit 2 Quantizern, nur gerechnet

    if nargin < 2, quantizer = 1; end
    if nargin < 3, neuronen = [400 32 10]; end

    takte = 0;                                      % für N Bilder zusammen
    macs  = 0;                                      % Multiplikationen für ein Bild
    lesen = ceil(N^2 / quantizer);                  % so lange dauert es, N^2 Summen abzuholen

    for s = 1:numel(neuronen) - 1
        K      = neuronen(s);                       % Zahlenpaare pro Neuron
        B      = ceil(neuronen(s+1) / N);           % Blöcke: immer N Neuronen auf einmal
        laden  = 2 * K;                             % Eingaben und erste Gewichte
        block  = K + 2 + lesen + 2 + 1;             % LESEN, PAUSE, HOLEN, ENDE und ein Takt für start
        takte  = takte + laden + B * block + lesen;
        macs   = macs + K * neuronen(s+1);
    end

    takte      = takte / N;                         % pro Bild, denn N Bilder laufen zusammen
    auslastung = macs / (takte * N^2);              % 1 heißt: jede Zelle rechnet in jedem Takt

    fprintf('%2d x %2d, %2d Quantizer: %7.1f Takte pro Bild, Auslastung %4.1f %%\n', ...
        N, N, quantizer, takte, 100 * auslastung);
end
