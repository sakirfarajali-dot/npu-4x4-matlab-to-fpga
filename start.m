function start()
% start.m
% Zuerst ausführen: danach findet MATLAB alle Dateien vom Training, vom Rechenmodell und vom Board.
% Raster und Simulink laufen in ihrem eigenen Ordner (02_MATLAB/3_Raster und 02_MATLAB/4_Simulink).

hier = fileparts(mfilename('fullpath'));
addpath(fullfile(hier, '01_Training'), ...
        fullfile(hier, '02_MATLAB', '1_Rechenmodell'), ...
        fullfile(hier, '02_MATLAB', '2_Testwerte'), ...
        fullfile(hier, '02_MATLAB', '5_Board'));
fprintf('Bereit. Zum Beispiel: male_ziffer oder teste_board("simulation", 4)\n');
end
