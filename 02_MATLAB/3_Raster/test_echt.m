W1     = int32(readmatrix('../daten/W1.csv'));
bilder = int32(readmatrix('../daten/bilder.csv'));

A = bilder(1:4, :);            % die ersten 4 Bilder
W = W1(:, 1:4);                % die ersten 4 Neuronen

[acc, takte] = rechne(A, W);

disp(acc)
fprintf('%d Takte\n', takte)

if isequal(double(acc), double(A) * double(W))
    disp('Alles gleich!')
else
    disp('Noch nicht gleich.')
end