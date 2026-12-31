function varargout = teste_board(anschluss, anzahl)
% Schickt das Netz und Testbilder an deine NPU auf dem Basys 3 und vergleicht mit MATLAB.
%
%   teste_board                     sucht das Board selbst, 100 Bilder
%   teste_board("/dev/cu.xxx", 20)  bestimmter Anschluss, 20 Bilder (Vielfaches von 4)
%   teste_board([], [5 8 20 31])    genau diese 4 Testbilder, siehe auch zeige_zahl.m
%   teste_board("simulation", 4)    ohne Board: Icarus spielt das Board (etwa 1 Minute)

    if ~isfile(which('netz_int8.mat')) || isempty(which('npu_schicht'))      % MATLAB kennt die Ordner noch nicht
        run(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'start.m'))
    end
    if nargin < 1 || isempty(anschluss), anschluss = suche_board(); end
    if nargin < 2, anzahl = 100; end
    if isscalar(anzahl)
        nummern = 1:anzahl;                         % die ersten Testbilder
    else
        nummern = anzahl;                           % genau diese Testbilder
        anzahl  = numel(nummern);
    end
    assert(mod(anzahl, 4) == 0, 'Immer 4 Bilder zusammen');

    % Was rechnet MATLAB?
    netz   = load('netz_int8.mat');
    [X, T] = lade_mnist('t10k');
    X  = X(nummern, :);
    T  = reshape(double(T(nummern)), [], 1);
    Y1 = npu_schicht(X,  netz.W1q, 1, netz.faktor1, netz.schieben1);
    Y2 = npu_schicht(Y1, netz.W2q, 0, netz.faktor2, netz.schieben2);
    Y2 = double(Y2(:, 1:10));

    % Die Bytes für das Board: ein Paket für das Netz, dann eins für je 4 Bilder
    daten  = [einstellung(netz.faktor1, netz.schieben1), gewichte(netz.W1q), ...
              einstellung(netz.faktor2, netz.schieben2), gewichte(netz.W2q)];
    daten  = daten([1:3, 12804:12806, 4:12803, 12807:end]);     % beide Einstellungen zuerst
    pakete = {uint8('?'), [uint8('W'), daten]};
    laenge = [1, 1];                                            % so viele Bytes antwortet das Board
    for b = 1:4:anzahl
        pakete{end+1} = [uint8('B'), bytes(X(b:b+3, :))];       %#ok<AGROW>
        laenge(end+1) = 46;                                     %#ok<AGROW>
    end

    % Schicken und Antworten holen
    if anschluss == "simulation"
        antworten = simuliere(pakete, laenge);
    else
        antworten = schicke(anschluss, pakete, laenge);
    end

    % Vergleichen
    assert(any(antworten{1} == 'NJ'), 'Das ist nicht die NPU');
    assert(antworten{2} == mod(sum(double(daten)), 256), 'Das Netz kam falsch an, bitte noch einmal');
    falsch  = 0;
    richtig = 0;
    erkannt = zeros(1, anzahl);
    for g = 1:anzahl/4
        a       = antworten{g + 2};
        bilder  = 4*g-3 : 4*g;
        Y       = reshape(double(typecast(a(1:40), 'int8')), 4, 10);    % Zeile = Bild
        ziffern = double(a(41:44)).';
        erkannt(bilder) = ziffern;
        falsch  = falsch  + nnz(Y ~= Y2(bilder, :));
        richtig = richtig + nnz(ziffern == T(bilder));
        takte   = double(a(45)) + 256 * double(a(46));
    end
    fprintf('%d Ausgänge verglichen, %d falsch\n', 10 * anzahl, falsch);
    fprintf('%d von %d Ziffern richtig erkannt\n', richtig, anzahl);
    fprintf('%d Takte für 4 Bilder, bei 25 MHz sind das %.0f µs\n', takte, takte / 25);
    if falsch == 0
        disp('Deine NPU rechnet genau wie MATLAB.')
    else
        disp('FEHLER: Das Board rechnet anders als MATLAB.')
    end
    if nargout > 0, varargout{1} = erkannt; end     % die Ziffern vom Board
end


function b = bytes(A)
% Zeilenweise als Bytes, negative Zahlen bleiben im Zweierkomplement
    b = typecast(int8(reshape(A, 1, [])), 'uint8');
end

function b = gewichte(W)
% Block für Block (4 Spalten), darin Zeile für Zeile
    b = uint8([]);
    for s = 1:4:size(W, 2)
        b = [b, bytes(W(:, s:s+3).')];                          %#ok<AGROW>
    end
end

function b = einstellung(faktor, schieben)
    b = uint8([mod(faktor, 256), floor(faktor / 256), schieben]);
end

function anschluss = suche_board()
    alle = serialportlist("available");
    alle = sort(alle(contains(alle, "cu.usbserial")));     % sort: MATLAB liefert sie ungeordnet
    assert(~isempty(alle), ['Kein Board gefunden. Eingesteckt und eingeschaltet?\n' ...
           'Ohne Board geht es so:  teste_board("simulation", 4)'], []);
    anschluss = alle(end);                          % das Basys 3 hat zwei: der letzte ist die UART
    fprintf('Benutze %s\n', anschluss);
end

function antworten = schicke(anschluss, pakete, laenge)
    s = serialport(anschluss, 115200, 'Timeout', 5);
    pause(0.5)                                      % falls das Board noch auf alte Bytes wartet
    flush(s)
    antworten = cell(size(pakete));
    for i = 1:numel(pakete)
        write(s, pakete{i}, 'uint8');
        a = uint8(read(s, laenge(i), 'uint8'));
        assert(numel(a) == laenge(i), 'Das Board antwortet nicht (Paket %d)', i);
        antworten{i} = a;
    end
end

function antworten = simuliere(pakete, laenge)
% Icarus liest die Bytes aus einer Datei und schreibt die Antworten in eine andere
    ordner = fullfile(fileparts(mfilename('fullpath')), '..', '..', '05_FPGA');
    hier   = tempname;
    mkdir(hier)
    datei = fopen(fullfile(hier, 'senden.txt'), 'w');
    for i = 1:numel(pakete)
        fprintf(datei, '%d %d\n', numel(pakete{i}), laenge(i));
        fprintf(datei, '%d\n', pakete{i});
    end
    fclose(datei);
    [status, text] = system(sprintf('bash "%s/simuliere_kabel.sh" "%s"', ordner, hier));
    assert(status == 0, text);
    a = uint8(load(fullfile(hier, 'antwort.txt')).');
    assert(numel(a) == sum(laenge), 'Falsche Länge der Antwort');
    antworten = mat2cell(a, 1, laenge);
    rmdir(hier, 's')
end
