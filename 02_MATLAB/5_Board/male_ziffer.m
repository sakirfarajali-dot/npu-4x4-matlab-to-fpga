function male_ziffer(wo)
% Male mit der Maus eine Ziffer. Dein Netz rechnet genau wie die NPU und sagt, welche es ist.
%
%   male_ziffer             MATLAB rechnet, ohne Board
%   male_ziffer("board")    dein Basys 3 rechnet. Es zeigt deine letzten 4 Ziffern, die neue rechts.

    if ~isfile(which('netz_int8.mat')) || isempty(which('npu_schicht'))      % MATLAB kennt die Ordner noch nicht
        run(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'start.m'))
    end
    netz   = load('netz_int8.mat');
    punkte = zeros(0, 2);                           % alle gemalten Punkte, NaN trennt zwei Striche
    bilder = zeros(4, 400, 'int8');                 % die letzten 4 Bilder für das Board, Zeile 4 ist das neue
    board  = [];                                    % die Verbindung, leer: MATLAB rechnet
    if nargin > 0 && wo == "board"
        board = board_verbinden(netz);
    end
    malt   = false;                                 % true, solange die Maustaste gedrückt ist
    rechnet = false;                                % true, solange das Board noch antwortet
    nochmal = false;                                % true: inzwischen kam ein neuer Strich dazu

    % Das Fenster: links malst du, in der Mitte steht die Eingabe, rechts stehen die 10 Ausgänge
    figure('Name', 'Male eine Ziffer', 'WindowStyle', 'normal', 'Position', [100 250 1200 430], ...
           'WindowButtonDownFcn', @druecken, 'WindowButtonMotionFcn', @bewegen, ...
           'WindowButtonUpFcn', @loslassen, 'DeleteFcn', @schliessen);
    colormap(gray)

    blatt = axes('Position', [0.02 0.04 0.33 0.86]);
    linie = plot(NaN, NaN, 'w', 'LineWidth', 14);
    axis([0 1 0 1]), axis square
    set(blatt, 'Color', 'k', 'YDir', 'reverse', 'XTick', [], 'YTick', [])
    disableDefaultInteractivity(blatt)              % sonst verschiebt die Maus das Blatt
    title('Male hier')

    axes('Position', [0.38 0.16 0.30 0.74])
    bild = imagesc(zeros(20), [0 127]);
    axis image off
    title('Das bekommt die NPU: 400 Zahlen')
    uicontrol('Style', 'pushbutton', 'String', 'Neu', 'Units', 'normalized', ...
              'Position', [0.48 0.04 0.10 0.08], 'Callback', @neu);

    antwort = axes('Position', [0.73 0.10 0.25 0.78]);
    balken  = bar(0:9, zeros(1, 10));
    axis([-0.6 9.6 -128 127])
    title('Das sagt die NPU')

    function druecken(~, ~)                         % neuer Strich
        p = get(blatt, 'CurrentPoint');
        if all(p(1, 1:2) >= 0 & p(1, 1:2) <= 1)     % nur auf dem Blatt
            malt   = true;
            punkte = [punkte; NaN NaN; p(1, 1:2)];
            bewegen
        end
    end

    function bewegen(~, ~)                          % Strich weiter malen
        if malt
            p      = get(blatt, 'CurrentPoint');
            punkte = [punkte; p(1, 1:2)];
            set(linie, 'XData', punkte(:, 1), 'YData', punkte(:, 2))
        end
    end

    function loslassen(~, ~)                        % Strich fertig: das Netz fragen
        if ~malt, return, end
        malt = false;
        B  = mache_bild(punkte);
        bilder(4, :) = reshape(B.', 1, 400);
        if isempty(board)                           % MATLAB rechnet
            Y1 = npu_schicht(bilder(4, :), netz.W1q, 1, netz.faktor1, netz.schieben1);
            Y2 = npu_schicht(Y1, netz.W2q, 0, netz.faktor2, netz.schieben2);
            [~, platz] = max(Y2(1:10));             % die größte der 10 Zahlen gewinnt
            ziffer = platz - 1;
        else                                        % das Board rechnet
            nochmal = true;
            if rechnet, return, end                 % es antwortet noch: gleich danach noch einmal fragen
            rechnet = true;
            aufraeumen = onCleanup(@fertig);
            while nochmal
                nochmal = false;
                [Y, ziffern] = board_erkenne(board, bilder);
            end
            if ~isgraphics(bild), return, end       % Fenster inzwischen geschlossen
            B      = reshape(bilder(4, :), 20, 20).';
            Y2     = Y(4, :);
            ziffer = ziffern(4);
        end
        set(bild, 'CData', double(B))
        set(balken, 'YData', double(Y2(1:10)))
        title(antwort, sprintf('Die NPU sagt: %d', ziffer), 'FontSize', 20)
    end

    function fertig()
        rechnet = false;
    end

    function neu(~, ~)                              % leeres Blatt
        if any(bilder(4, :))                        % die alten Bilder rücken nach links
            bilder = [bilder(2:4, :); zeros(1, 400, 'int8')];
        end
        punkte = zeros(0, 2);
        set(linie, 'XData', NaN, 'YData', NaN)
    end

    function schliessen(~, ~)                       % Fenster zu: den Anschluss wieder freigeben
        delete(board)
    end
end


function B = mache_bild(punkte)
% Macht aus den Punkten ein Bild wie in MNIST: gleiche Größe, gleiche Strichbreite, gleiche Mitte.

    % Die längere Seite der Ziffer wird 20 Bildpunkte lang, die Strichbreite schon mitgezählt
    kasten = [min(punkte); max(punkte)];
    punkte = (punkte - mean(kasten)) * 17.6 / max([diff(kasten) 0.1]);

    % Den Schwerpunkt in die Mitte schieben und noch einmal malen
    [x, y] = meshgrid(-13.5:13.5);                  % 28 x 28 Bildpunkte, 0 ist die Mitte
    B      = male(punkte, x, y);
    mitte  = [sum(B(:) .* x(:)), sum(B(:) .* y(:))] / sum(B(:));
    B      = male(punkte - mitte, x, y);
    B      = int8(floor(127 * B(5:24, 5:24)));      % ohne Rand, wie in lade_mnist
end


function B = male(punkte, x, y)
% Helligkeit von jedem Bildpunkt: 1 auf dem Strich, 0 weit weg.

    abstand = inf(28);
    for n = 1:size(punkte, 1) - 1
        a = punkte(n, :);                           % ein Stück Strich: von a aus in Richtung v
        v = punkte(n+1, :) - a;
        t = ((x - a(1)) * v(1) + (y - a(2)) * v(2)) / max(v * v.', eps);
        t = min(max(t, 0), 1);                      % die nächste Stelle auf dem Stück
        abstand = min(abstand, hypot(x - a(1) - t*v(1), y - a(2) - t*v(2)));
    end
    B = min(max(1.7 - abstand, 0), 1);
end
