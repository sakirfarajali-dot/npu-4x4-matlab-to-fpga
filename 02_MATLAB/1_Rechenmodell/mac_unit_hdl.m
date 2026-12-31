function acc_out = mac_unit_hdl(a, b, clr, en)
%#codegen
% MAC-Einheit mit Register. Ein Aufruf = ein Takt.

persistent acc                          % das Register
if isempty(acc)
    acc = int32(0);                     % Startwert nach dem Reset
end

acc_out = acc;                          % Ausgang: Wert vor der Taktflanke

if clr
    acc = int32(0);                     % Summe löschen
elseif en
    acc = acc + int32(a) * int32(b);    % alte Summe + Produkt
end
end