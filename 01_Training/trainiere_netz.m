% trainiere_netz.m
% Trainiert ein kleines Netz für die NPU, nur mit normalem MATLAB:
% 20 x 20 Bildpunkte -> 32 Neuronen mit ReLU -> 10 Ziffern

rng(1);
neuronen = 32;                                      % ein Vielfaches von 4, wegen der Blöcke
lernrate = 0.5;                                     % wie groß ein Lernschritt ist

[X, T]         = lade_mnist('train');               % 60000 Bilder zum Lernen
[Xtest, Ttest] = lade_mnist('t10k');                % 10000 Bilder, die das Netz nie sieht
X     = double(X) / 127;
Xtest = double(Xtest) / 127;
soll  = double(T == 0:9);                           % 1 bei der richtigen Ziffer, sonst 0

K  = size(X, 2);                                    % 400 Bildpunkte
W1 = 0.2 * rand(K, neuronen)  - 0.09;               % etwas mehr Plus, damit kein Neuron tot startet
W2 = 0.2 * rand(neuronen, 10) - 0.1;

schritt = 0;
zeige_lernen(W1, W2, Xtest, Ttest, schritt);        % Fenster öffnen
pause(2)

for durchgang = 1:10
    [~, reihe] = sort(rand(60000, 1));              % Bilder mischen

    for anfang = 1:100:60000
        nr = reihe(anfang : anfang+99);             % immer 100 Bilder auf einmal
        A  = X(nr, :);

        % Vorwärts: genau das rechnet später die NPU
        C1 = A * W1;
        Y1 = max(C1, 0);
        C2 = Y1 * W2;

        % Vergleichen: aus C2 werden Wahrscheinlichkeiten, dann Fehler = ist - soll
        P  = exp(C2 - max(C2, [], 2));
        P  = P ./ sum(P, 2);
        F2 = (P - soll(nr, :)) / 100;

        % Rückwärts: den Fehler auf die Gewichte verteilen und sie ein Stück verbessern
        F1 = (F2 * W2.') .* (C1 > 0);
        W2 = W2 - lernrate * (Y1.' * F2);
        W1 = W1 - lernrate * (A.'  * F1);

        % Zuschauen: am Anfang alle 5 Schritte, später alle 100
        schritt = schritt + 1;
        if (schritt <= 200 && mod(schritt, 5) == 0) || mod(schritt, 100) == 0
            zeige_lernen(W1, W2, Xtest, Ttest, schritt);
            pause(0.1)
        end
    end

    lernrate = 0.8 * lernrate;                      % zum Schluss kleinere Schritte

    % Prüfen: die größte der 10 Zahlen gewinnt
    [~, platz]  = max(max(Xtest * W1, 0) * W2, [], 2);
    genauigkeit = 100 * mean(platz - 1 == Ttest);
    fprintf('Durchgang %2d: %.2f %% der Testbilder richtig\n', durchgang, genauigkeit);
end

save(fullfile(fileparts(mfilename('fullpath')), 'gewichte.mat'), 'W1', 'W2');
fprintf('Gewichte für %d Neuronen gespeichert\n', neuronen);
