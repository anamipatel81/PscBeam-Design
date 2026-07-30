% Read input CSV
data = readtable('beam_inputs_500.csv');  % Replace with your filename

% Extract first row of data
inputs.Span = data.Span(500);
inputs.DL = data.Moment(500);
inputs.Concrete_Grade = data.Concrete_Grade(500);
inputs.Steel_Grade = data.Steel_Grade(500);
inputs.Prestressing_Force = data.Prestressing_Force(500);
inputs.Support_Condition = char(data.Support_Condition{500});  % Important for string

% Run design function
results = designPSCBeam(inputs);

% Visualize
visualizePSCBeam(inputs, results);
