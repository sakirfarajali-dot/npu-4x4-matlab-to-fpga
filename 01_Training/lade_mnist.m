function [X, T] = lade_mnist(teil)
% Lädt die MNIST-Ziffern. teil ist 'train' (60000 Bilder) oder 't10k' (10000 Testbilder).
% X: eine Zeile pro Bild mit 20 x 20 = 400 Bildpunkten, 0 ist schwarz und 127 ist weiß
% T: die richtigen Ziffern, 0 bis 9

    X = lies([teil '-images-idx3-ubyte'], 16);
    X = reshape(X, 28, 28, []);
    X = X(5:24, 5:24, :);                           % auf jeder Seite 4 Bildpunkte Rand weg
    X = bitshift(reshape(X, 400, []), -1).';        % aus 0..255 wird 0..127
    X = int8(X);                                    % das passt jetzt in int8
    T = double(lies([teil '-labels-idx1-ubyte'], 8));
end


function daten = lies(name, kopf)
% Holt die Datei beim ersten Mal aus dem Internet und liest alle Bytes nach dem Kopf.

    ordner = fullfile(fileparts(mfilename('fullpath')), 'mnist');
    datei  = fullfile(ordner, name);
    if ~isfile(datei)
        gunzip(['https://ossci-datasets.s3.amazonaws.com/mnist/' name '.gz'], ordner);
    end
    f     = fopen(datei);
    daten = fread(f, Inf, '*uint8');
    fclose(f);
    daten = daten(kopf+1 : end);
end
