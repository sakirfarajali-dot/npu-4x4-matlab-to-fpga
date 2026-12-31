A = int32([2 5 1 0             % 4 kleine Bilder mit je 4 Punkten
            1 0 2 4
            3 1 1 0
            0 2 5 1]);
W = int32([ 3  1  0  2         % jede Spalte ist ein Neuron
            -1 -2  1  0
            4  3 -1  1
            1  0  2 -3]);

acc = zeros(4, 4, 'int32');    % 16 Speicher, alle leer
a   = zeros(4, 4, 'int32');
w   = zeros(4, 4, 'int32');

for takt = 1:10
    a_links = zeros(4, 1, 'int32');
    w_oben  = zeros(1, 4, 'int32');
    for n = 1:4
        k = takt - n + 1;          % Zeile und Spalte n starten n-1 Takte später
        if k >= 1 && k <= 4
            a_links(n) = A(n, k);
            w_oben(n)  = W(k, n);
        end
    end
    [acc, a, w] = raster(acc, a, w, a_links, w_oben);
end

disp('Dein Raster:')
disp(acc)
disp('MATLAB zum Vergleich:')
disp(double(A) * double(W))
if isequal(double(acc), double(A) * double(W))
    disp('Alles gleich!')
else
    disp('Noch nicht gleich.')
end