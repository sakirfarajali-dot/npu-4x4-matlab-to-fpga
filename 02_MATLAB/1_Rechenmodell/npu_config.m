function npu = npu_config()

cfg = project_config();

npu.rows    = cfg.rows;
npu.columns = cfg.columns;

% Hier kommen deine vier Zeilen:
npu.input_width = 8;         % 8 Bit
npu.weight_width  = 8;    % 8 Bit
npu.product_width  = npu.input_width + npu.weight_width;  %  berechnen: input_width + weight_width
npu.accumulator_width  = 32;  % Bit

end