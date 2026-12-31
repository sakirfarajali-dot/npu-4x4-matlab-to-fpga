a  = int32([2  5  1  0]);      % Eingaben, am Ende eine 0 zum Auffüllen
w1 = int32([3 -1  4  0]);      % Gewichte Neuron 1
w2 = int32([0  1 -2  3]);      % Gewichte Neuron 2, einen Takt später

acc1 = int32(0);               % Speicher in PE 1
acc2 = int32(0);               % Speicher in PE 2
a_rechts = int32(0);           % Speicher zwischen PE 1 und PE 2

for takt = 1:4
    a2 = a_rechts;                                     % das a vom Takt davor
    [acc1, a_rechts] = pe(acc1, a(takt), w1(takt));    % PE 1
    acc2 = pe(acc2, a2, w2(takt));                     % PE 2

    fprintf('Takt %d:  PE1: a=%d w=%2d acc=%2d   |   PE2: a=%d w=%2d acc=%2d\n', ...
        takt, a(takt), w1(takt), acc1, a2, w2(takt), acc2);
end