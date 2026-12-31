function [Y, faktor, schieben] = npu_schicht(A, W, relu_an, faktor, schieben)
% Rechnet eine Schicht genau wie die NPU: ganze Zahlen, ReLU, Quantizer.
% Ohne faktor und schieben sucht die Funktion sie selbst: Aus der größten Summe wird 127.

    C = int32(double(A) * double(W));               % alle Summen, ganze Zahlen ohne Fehler
    if relu_an
        C = max(C, 0);
    end

    if nargin < 5
        skala    = 127 / double(max(abs(C(:))));
        schieben = min(31, floor(log2(32767 / skala)));
        faktor   = round(skala * 2^schieben);
    end

    Y = quantizer(C, faktor, schieben);
end
