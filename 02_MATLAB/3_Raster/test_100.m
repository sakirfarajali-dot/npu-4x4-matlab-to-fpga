W1      = int32(readmatrix('../daten/W1.csv'));
W2      = int32(readmatrix('../daten/W2.csv'));
bilder  = int32(readmatrix('../daten/bilder.csv'));
ziffern = readmatrix('../daten/ziffern.csv');

W2 = [W2, zeros(32, 2, 'int32')];

richtig = 0;
takte   = 0;

for start = 1:4:100                             % 25-mal 4 Bilder
    nr = start:start+3;                         % die Nummern dieser 4 Bilder
    X  = bilder(nr, :);                          % diese 4 Bilder holen

    [summe, t1] = schicht(X, W1);
    h = min(127, bitshift(max(0, summe), -12));     % ReLU, >> 12, max. 127
    [y, t2] = schicht(h, W2);

    [~, platz] = max(y(:, 1:10), [], 2);
    antwort = platz - 1;

    for b = 1:4
        if antwort(b) == ziffern(nr(b))
            richtig = richtig + 1;             % eins mehr
        else
            fprintf('Bild %d:  NPU sagt %d,  richtig ist %d\n', nr(b), antwort(b), ziffern(nr(b)));
        end
    end
    takte = takte + t1 + t2;
end

fprintf('%d von 100 richtig\n', richtig);
fprintf('%d Takte\n', takte);