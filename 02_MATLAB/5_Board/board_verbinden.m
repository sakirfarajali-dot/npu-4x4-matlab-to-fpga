function s = board_verbinden(netz)
% Öffnet die Verbindung zum Basys 3 und schickt das Netz auf das Board.
% netz kommt aus: netz = load('netz_int8.mat')

    alle = sort(serialportlist("available"));
    alle = alle(contains(alle, "cu.usbserial"));
    assert(~isempty(alle), 'Kein Board gefunden. Eingesteckt, eingeschaltet und kein anderes Fenster damit verbunden?');
    s = serialport(alle(end), 115200, 'Timeout', 5);    % der letzte Anschluss ist die UART
    pause(0.5)                                          % falls das Board noch auf alte Bytes wartet
    flush(s)

    % Lebt die NPU?
    write(s, uint8('?'), 'uint8');
    a = read(s, 1, 'uint8');
    assert(~isempty(a) && any(a == 'NJ'), ...
        'Das Board antwortet nicht. Zuerst laden: openFPGALoader -b basys3 npu_board.bit');

    % Beide Einstellungen, dann alle Gewichte
    daten = [einstellung(netz.faktor1, netz.schieben1), einstellung(netz.faktor2, netz.schieben2), ...
             gewichte(netz.W1q), gewichte(netz.W2q)];
    write(s, [uint8('W'), daten], 'uint8');
    a = read(s, 1, 'uint8');                            % das Board schickt die Prüfsumme zurück
    assert(isequal(double(a), mod(sum(double(daten)), 256)), 'Das Netz kam falsch an, bitte noch einmal');
end


function b = gewichte(W)
% Block für Block (4 Spalten), darin Zeile für Zeile
    b = uint8([]);
    for s = 1:4:size(W, 2)
        b = [b, typecast(int8(reshape(W(:, s:s+3).', 1, [])), 'uint8')];    %#ok<AGROW>
    end
end

function b = einstellung(faktor, schieben)
    b = uint8([mod(faktor, 256), floor(faktor / 256), schieben]);
end
