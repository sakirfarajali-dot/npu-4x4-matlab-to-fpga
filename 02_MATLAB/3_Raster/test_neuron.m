W1     = int32(readmatrix('../daten/W1.csv'));       % 400 x 32 Gewichte
bilder = int32(readmatrix('../daten/bilder.csv'));   % 100 Bilder, je 400 Punkte

a = bilder(1, :);              % Zeile 1    = erstes Bild
w = W1(:, 1);                       % Spalte 1 von W1 = erstes Neuron

acc = int32(0);                % Speicher leeren
verlauf = zeros(1, 400);

for takt = 1:400
    acc = mac(acc, a(takt), w(takt));                 % ein Takt, wie in test_mac.m
    verlauf(takt) = acc;
end

fprintf('Ergebnis nach 400 Takten: %d\n', acc);

subplot(1, 2, 1)
imagesc(reshape(a, 20, 20)')   % das Bild anzeigen
axis image
colormap gray
title('Bild 1')

subplot(1, 2, 2)
plot(verlauf, 'LineWidth', 2)
grid on
xlabel('Takt')
ylabel('acc')
title('So wächst die Summe')