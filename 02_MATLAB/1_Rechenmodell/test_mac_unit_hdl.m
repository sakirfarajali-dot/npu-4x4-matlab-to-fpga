% test_mac_unit_hdl.m
% Dieselben Schritte wie in tb_mac_unit.sv. Jeder Aufruf ist ein Takt.

clear mac_unit_hdl                      % Register auf Startwert setzen

a   = int8([1 2 0 0 -3 0]);
b   = int8([1 3 0 0  2 0]);
clr = logical([0 0 0 1 0 0]);
en  = logical([1 1 0 0 1 0]);

for takt = 1:numel(a)
    acc = mac_unit_hdl(a(takt), b(takt), clr(takt), en(takt));
    fprintf('Takt %d: acc = %d\n', takt, acc);
end