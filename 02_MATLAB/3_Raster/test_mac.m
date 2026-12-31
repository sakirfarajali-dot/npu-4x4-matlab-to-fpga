a = int32([2 5 1]); 
w = int32([3 -1 4]); 

acc = int32(0); 
verlauf = zeros(1, 3); 

for takt = 1:3 
    acc = mac(acc, a(takt), w(takt));
    fprintf('Takt %d:  a = %d  w = %2d  acc = %d\n', takt, a(takt), w(takt), acc);
    verlauf(takt) = acc;
end 
bar(verlauf)
xlabel('Takt')
ylabel('acc')
title('Der Speicher acc im MAC')