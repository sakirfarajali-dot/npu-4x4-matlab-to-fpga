function y = quantizer(x, faktor, schieben)
% Macht aus 32-Bit-Summen 8-Bit-Zahlen: y = x * faktor / 2^schieben, gerundet.

produkt = int64(x) .* int64(faktor);              % ganze Zahlen, kein Komma
haelfte = bitshift(int64(1), schieben - 1);       % entspricht 0,5 nach dem Schieben
y = int8(bitshift(produkt + haelfte, -schieben)); % int8 begrenzt auf -128 bis 127
end