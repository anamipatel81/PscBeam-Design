beam_Data = readtable('beam_inputs_500.csv');
num_Cases = height(beam_Data);

results = cell(num_Cases, 1);

for i = 1:num_Cases
    inputs = table2struct(beam_Data(i, :));
    
    results{i} = designPSCBeam(inputs);
end

save('beamDesignResults.mat', 'results');

disp(results{502});

disp('Beam design processing completed for all cases.');
