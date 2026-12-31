fprintf('Tests fuer mac_array_4x4:\n\n');

% Test 1: Beispiel aus Kapitel 5
A = int8([1 2; 3 4; 5 6; 7 8]);
B = int8([1 2 3 4; 2 3 4 5]);
richtig = int32([5 8 11 14; 11 18 25 32; 17 28 39 50; 23 38 53 68]);

C = mac_array_4x4(A, B);
assert(isequal(C, richtig));
fprintf('Test 1 bestanden: Beispiel aus Kapitel 5\n');

% Test 2: 100 Zufallsmatrizen
for n = 1:100
    K = randi(16);                            % zufällige Länge von 1 bis 16
    A = int8(randi([-128 127], 4, K));
    B = int8(randi([-128 127], K, 4));
    richtig = int32(double(A) * double(B));   % MATLAB rechnet zum Vergleich selbst

    C = mac_array_4x4(A, B);
    assert(isequal(C, richtig));

end
fprintf('Test 2 bestanden: 100 Zufallsmatrizen\n');