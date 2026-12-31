function [acc, a, w] = raster(acc, a, w, a_links, w_oben)
    a_ein = [a_links, a(:, 1:3)]; 
    w_ein = [w_oben; w(1:3, :)]; 

    for z = 1:4 
        for  s = 1:4
            [acc(z, s), a(z, s), w(z, s)] = pe(acc(z, s), a_ein(z, s), w_ein(z, s));
        end 
    end 
end 