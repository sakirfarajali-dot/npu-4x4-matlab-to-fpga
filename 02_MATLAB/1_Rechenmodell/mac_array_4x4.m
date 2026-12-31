function C = mac_array_4x4(A, B)

npu = npu_config();
K   = size(A, 2);                              % Anzahl der Rechenschritte
C   = zeros(npu.rows, npu.columns, 'int32');   % leere 4x4-Ergebnismatrix

for i = 1:npu.rows
    for j = 1:npu.columns

        accumulator = int32(0);                % jede Einheit startet bei 0

        for k = 1:K
            accumulator = mac_unit(A(i,k), B(k,j), accumulator);
        end

        C(i,j) = accumulator;                  % fertiges Ergebnis speichern

    end
end

end