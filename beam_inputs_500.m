num_Beams = 1000;

% Beam ID
Beam_ID = (1:num_Beams)';

% Span (m): 5 to 15m
Span = 5 + (15 - 5) .* rand(num_Beams, 1);

% Design Moment (kN.m):
Moment = 100 + (800 - 100) .* (1 + rand(num_Beams, 1));  % e.g., 100 to 800 kNm

% Shear (kN): Between 100 and 800 kN
Shear = 100 + (800 - 100) .* rand(num_Beams, 1);

% No of beams in system: 1 = single, 2 = double, 3 = multiple
No_Of_Beams = randi([1, 3], num_Beams, 1);

% Concrete Grade (MPa): Adjust based on span
Concrete_Grade = zeros(num_Beams, 1);
for i = 1:num_Beams
    if Span(i) > 30
        Concrete_Grade(i) = 60;
    elseif Span(i) > 20
        Concrete_Grade(i) = 50;
    else
        grades = [40, 50, 60];
        Concrete_Grade(i) = grades(randi(3));
    end
end

% Prestressing Steel Grade (MPa): 1860 or 2000
Steel_Grade = [1860, 2000];
Steel_Grade = Steel_Grade(randi(length(Steel_Grade), num_Beams, 1))';

% Prestressing Force (kN):
Prestressing_Force = 600 + (1200 - 600) .* rand(num_Beams, 1);  % 600 kN to 1200 kN

% Support Condition: Randomly assign
supportConditions = {'SimplySupported', 'Fixed', 'Cantilever'};
Support_Condition = supportConditions(randi(3, num_Beams, 1))';

% Create table
beam_Data = table(Beam_ID, Span, Moment, Shear, Deflection_Limit, No_Of_Beams, ...
    Concrete_Grade, Steel_Grade, Prestressing_Force, Support_Condition);

% Save to CSV
writetable(beam_Data, 'beam_inputs_500.csv');

disp('✅ CSV file generated: beam_inputs_500.csv with realistic values and support condition.'); 