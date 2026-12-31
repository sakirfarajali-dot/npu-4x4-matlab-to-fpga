% test_bitbreiten.m
% Wie viele Bits brauchen die Gewichte? Probiert 8 bis 2 Bits an 10000 Testbildern aus.
% Zwei Arten zu runden: ein Maßstab für die ganze Schicht oder ein eigener für jedes Neuron.

load('gewichte.mat', 'W1', 'W2');
[X, T] = lade_mnist('t10k');
X = double(X);

runde = @(W, g, bits) round((2^(bits-1) - 1) * W ./ g) .* g / (2^(bits-1) - 1);
treffer = @(A, B) 100 * mean(beste(max(X * A, 0) * B) - 1 == T);

fprintf('Kommazahlen: %.2f %%\n\n', treffer(W1, W2));
fprintf('Bits   ein Maßstab   einer pro Neuron\n');
for bits = 8:-1:2
    schicht = treffer(runde(W1, max(abs(W1(:))), bits), runde(W2, max(abs(W2(:))), bits));
    neuron  = treffer(runde(W1, max(abs(W1)),    bits), runde(W2, max(abs(W2)),    bits));
    fprintf('%3d %11.2f %% %14.2f %%\n', bits, schicht, neuron);
end

% Wie viele Zahlen sind 0? Eine Multiplikation mit 0 könnte man sich sparen.
Y = max(X * W1, 0);
fprintf('\nNullen in den Bildern:       %.0f %%\n', 100 * mean(X(:) == 0));
fprintf('Nullen nach ReLU, Schicht 1: %.0f %%\n', 100 * mean(Y(:) == 0));

function p = beste(Z)
    [~, p] = max(Z, [], 2);                         % die größte der 10 Zahlen gewinnt
end
