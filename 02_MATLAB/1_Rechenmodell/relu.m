function y = relu(x)
% relu.m
% Macht jede negative Zahl zu 0. Alle anderen bleiben gleich.

y = max(x, int32(0));       % die größere der beiden Zahlen

end
