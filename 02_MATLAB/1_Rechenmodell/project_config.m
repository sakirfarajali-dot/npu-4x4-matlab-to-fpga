function config = project_config()
%PROJECT_CONFIG  Zentrale Einstellungen der 4x4-NPU

config.project_name     = 'MAC_Array_4x4';

config.rows             = 4;
config.columns          = 4;
config.num_mac_units    = config.rows * config.columns;

config.input_type       = 'int8';
config.weight_type      = 'int8';
config.accumulator_type = 'int32';
config.output_type      = 'int8';

end