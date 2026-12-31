% test_quantizer.m
% Prüft den Quantizer und vergleicht Runden mit Abschneiden.

faktor   = 21307;                       % 21307 / 2^24 ist etwa 0,00127
schieben = 24;

% 1. Einzelne Werte
assert(quantizer(int32(0),      faktor, schieben) == 0);
assert(quantizer(int32(1000),   faktor, schieben) == 1);
assert(quantizer(int32(1200),   faktor, schieben) == 2);      % 1,52 wird aufgerundet
assert(quantizer(int32(100000), faktor, schieben) == 127);
assert(quantizer(int32(500000), faktor, schieben) == 127);    % wird begrenzt
disp('Alle Werte richtig');

% 2. Fehler mit und ohne Runden
x     = int32((0:100000)');
genau = double(x) * faktor / 2^schieben;                      % exakt, mit Komma
mit   = double(quantizer(x, faktor, schieben));
ohne  = floor(genau);                                         % nur schieben
fprintf('mit Runden:   mittlerer Fehler %6.3f\n', mean(mit  - genau));
fprintf('ohne Runden:  mittlerer Fehler %6.3f\n', mean(ohne - genau));