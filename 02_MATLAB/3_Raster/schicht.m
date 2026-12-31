function [Y, takte] = schicht(X, W)
    N     = size(W, 2);                % Anzahl der Neuronen
    Y     = zeros(4, N, 'int32');
    takte = 0;
    
    for start = 1:4:N                  % 1, 5, 9, 13, ...
        spalten = start:start+3;       % immer 4 Neuronen zusammen
        [Y(:, spalten), t] = rechne(X, W(:, spalten));
        takte = takte + t;                   % alte Takte plus t
    end
end