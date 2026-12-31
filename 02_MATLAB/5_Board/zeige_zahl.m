function zeige_zahl(zahl, anschluss)
% Schickt eine Zahl mit 4 Ziffern als handgeschriebene Bilder an dein Board.
%
%   zeige_zahl(1997)        auf dem Board soll 1997 stehen
%   zeige_zahl("0042")      mit Nullen am Anfang: in Anführungszeichen
%
% Die Bilder werden jedes Mal zufällig gewählt, also immer eine andere Handschrift.

    if nargin < 2, anschluss = []; end              % teste_board sucht das Board selbst
    if isnumeric(zahl), zahl = sprintf('%04d', zahl); end
    ziffern = char(zahl) - '0';
    assert(numel(ziffern) == 4 && all(ziffern >= 0 & ziffern <= 9), 'Bitte genau 4 Ziffern, zum Beispiel 1997');

    % Zu jeder Ziffer ein Testbild suchen
    [X, T]  = lade_mnist('t10k');
    nummern = zeros(1, 4);
    for i = 1:4
        passend    = find(T == ziffern(i));
        nummern(i) = passend(randi(numel(passend)));
    end

    % Das Board fragen
    erkannt = teste_board(anschluss, nummern);

    % Die 4 Bilder zeigen, darunter die Antwort vom Board
    figure('Name', 'Das hat dein Board gelesen', 'Color', 'w');
    colormap(gray)
    for i = 1:4
        subplot(1, 4, i)
        imagesc(reshape(double(X(nummern(i), :)), 20, 20).', [0 127])
        axis image off
        title(sprintf('Board: %d', erkannt(i)), 'FontSize', 16, 'Color', 'k')
    end

    fprintf('Geschickt: %s   Board zeigt: %s\n', char(ziffern + '0'), char(erkannt + '0'));
    if any(erkannt ~= ziffern)
        disp('Diese Handschrift hat das Netz falsch gelesen. Starte noch einmal, dann kommen andere Bilder.')
    end
end
