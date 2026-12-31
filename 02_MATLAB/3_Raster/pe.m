function [acc, a_rechts, w_unten] = pe(acc, a, w)
    acc = mac(acc, a, w);
    a_rechts = a; 
    w_unten = w; 
end 
