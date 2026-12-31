bilder = readmatrix('../daten/bilder.csv');
W1     = readmatrix('../daten/W1.csv');

A = bilder(1:4, :);              % die ersten 4 Bilder
W = W1(:, 1:4);                  % die ersten 4 Neuronen

a_ein = zeros(4, 410);           % 4 Zeilen, überall 0
w_ein = zeros(4, 410);

for n = 1:4
    a_ein(n, n:n+399) = A(n, :);      % Zeile n startet n-1 Takte später
    w_ein(n, n:n+399) = W(:, n)';     % Spalte n auch
end