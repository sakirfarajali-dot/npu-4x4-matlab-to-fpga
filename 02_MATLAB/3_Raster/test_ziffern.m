W1      = int32(readmatrix('../daten/W1.csv'));
W2      = int32(readmatrix('../daten/W2.csv'));
bilder  = int32(readmatrix('../daten/bilder.csv'));
ziffern = readmatrix('../daten/ziffern.csv');

W2 = [W2, zeros(32, 2, 'int32')];      % 2 leere Neuronen dazu: aus 10 werden 12

X = bilder(1:4, :);                    % die ersten 4 Bilder

[summe, t1] = schicht(X, W1);          % Schicht 1: 32 Neuronen
h = max(0, summe);                     % ReLU
h = bitshift(h, -12);                  % >> 12, wie in Python
h = min(127, h);                       % nie größer als 127

[y, t2] = schicht(h, W2);              % Schicht 2

[~, platz] = max(y(:, 1:10), [], 2);   % wo steht die größte Zahl?
antwort = platz - 1;                   % MATLAB zählt ab 1, Ziffern beginnen bei 0

for b = 1:4
    fprintf('Bild %d:  NPU sagt %d,  richtig ist %d\n', b, antwort(b), ziffern(b));
end
fprintf('%d Takte\n', t1 + t2);

for b = 1:4
    subplot(1, 4, b)
    imagesc(reshape(X(b, :), 20, 20)')
    axis image off
    colormap gray
    title(sprintf('NPU: %d', antwort(b)))
end