
% test_mac_unit.m
% Testprogramm für mac_unit

clc;
clear;

fprintf('Tests fuer mac_unit:\n\n');

% Test 1
result = mac_unit(int8(100), int8(2), int32(0));
assert(result == 200);
fprintf('Test 1 bestanden: %d\n', result);

% Test 2
result = mac_unit(int8(-5), int8(7), int32(100));
assert(result == 65);
fprintf('Test 2 bestanden: %d\n', result);

% Test 3: Negativer Wert
result = mac_unit(int8(-10), int8(3), int32(50));
assert(result == 20);
fprintf('Test 3 bestanden: %d\n', result);

% Test 4: Grenzwert -128
result = mac_unit(int8(-128), int8(1), int32(0));
assert(result == -128);
fprintf('Test 4 bestanden: %d\n', result);

% Test 5: Zwei negative Werte
result = mac_unit(int8(-128), int8(-1), int32(0));
assert(result == 128);
fprintf('Test 5 bestanden: %d\n', result);

% Test 6: Groesseres Ergebnis
result = mac_unit(int8(127), int8(127), int32(1000));
assert(result == 17129);
fprintf('Test 6 bestanden: %d\n', result);

% Test 7: größtes Produkt
result = mac_unit(int8(-128), int8(-128), int32(0));
assert(result == 16384);
fprintf('Test 7 bestanden: %d\n', result);

fprintf('\nAlle Tests erfolgreich bestanden!\n');
