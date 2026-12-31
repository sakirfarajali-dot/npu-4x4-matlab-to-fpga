% runde_netz.m
% Macht aus den trainierten Gewichten int8-Zahlen und prüft, wie gut das Netz damit noch ist.

load('gewichte.mat', 'W1', 'W2');
X              = lade_mnist('train');
[Xtest, Ttest] = lade_mnist('t10k');

% 1. Gewichte: Das größte wird 127, alle anderen im gleichen Verhältnis
W1q = int8(round(127 * W1 / max(abs(W1(:)))));
W2q = int8(round(127 * W2 / max(abs(W2(:)))));
W2q(:, 11:12) = 0;                                  % die NPU rechnet 4 Spalten pro Block: 12 statt 10

% 2. faktor und schieben für beide Schichten mit den Trainingsbildern suchen
[Y1, faktor1, schieben1] = npu_schicht(X, W1q, 1);
[~,  faktor2, schieben2] = npu_schicht(Y1, W2q, 0);

% 3. Die 10000 Testbilder rechnen, einmal mit Kommazahlen und einmal wie die NPU
Z  = max(double(Xtest) * W1, 0) * W2;
Y1 = npu_schicht(Xtest, W1q, 1, faktor1, schieben1);
Y2 = npu_schicht(Y1, W2q, 0, faktor2, schieben2);

[~, platz_komma] = max(Z, [], 2);
[~, platz_int8]  = max(Y2(:, 1:10), [], 2);

save(fullfile(fileparts(mfilename('fullpath')), 'netz_int8.mat'), 'W1q', 'W2q', 'faktor1', 'schieben1', 'faktor2', 'schieben2');
fprintf('%d Neuronen\n', size(W1, 2));
fprintf('Schicht 1: faktor %d, schieben %d\n', faktor1, schieben1);
fprintf('Schicht 2: faktor %d, schieben %d\n', faktor2, schieben2);
fprintf('Kommazahlen: %.2f %% richtig\n', 100 * mean(platz_komma - 1 == Ttest));
fprintf('int8:        %.2f %% richtig\n', 100 * mean(platz_int8 - 1 == Ttest));
