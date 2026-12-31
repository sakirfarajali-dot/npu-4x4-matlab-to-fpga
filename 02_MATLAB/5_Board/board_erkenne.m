function [Y, ziffern] = board_erkenne(s, X)
% Schickt 4 Bilder an das Board. X hat 4 Zeilen mit je 400 Bildpunkten.
% Y: die 10 Ausgänge von jedem Bild (4 x 10), ziffern: die 4 Zahlen auf der Anzeige.

    write(s, [uint8('B'), typecast(int8(reshape(X, 1, [])), 'uint8')], 'uint8');
    a = uint8(read(s, 46, 'uint8'));
    assert(numel(a) == 46, 'Das Board antwortet nicht');
    Y       = reshape(typecast(a(1:40), 'int8'), 4, 10);
    ziffern = double(a(41:44));
end
