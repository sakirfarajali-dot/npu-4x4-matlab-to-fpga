function [acc, takte] = rechne(A, W)
    K = size(A, 2); 
    takte = K + 6; 

    acc = zeros(4, 4,'int32'); 
    a = zeros(4, 4, 'int32'); 
    w = zeros(4, 4, 'int32'); 

    for takt = 1:takte
        a_links = zeros(4, 1, 'int32'); 
        w_oben = zeros(1, 4, 'int32'); 

        for n = 1:4
            k = takt - n + 1; 
            if k >= 1 && k <= K
                a_links(n) = A(n, k); 
                w_oben(n) = W(k, n); 
            end
        end 
         [acc, a, w] = raster(acc, a, w, a_links, w_oben);
    end 
end 

