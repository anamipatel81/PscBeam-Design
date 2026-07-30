% Read the full CSV
data = readtable('beam_inputs_500.csv');  % Replace with your CSV file name

n = height(data);  % number of beams

% Initialize arrays
beamWidth = zeros(n,1);
beamDepth = zeros(n,1);
span = zeros(n,1);
prestressApplied = zeros(n,1);
prestressEffective = zeros(n,1);
topStress = zeros(n,1);
bottomStress = zeros(n,1);
transferStress = zeros(n,1);
deflection = zeros(n,1);
status = strings(n,1);

% Process each beam
for i = 1:n
    inputs.Span = data.Span(i);
    inputs.Moment = data.Moment(i);
    inputs.Concrete_Grade = data.Concrete_Grade(i);
    inputs.Steel_Grade = data.Steel_Grade(i);
    inputs.Prestressing_Force = data.Prestressing_Force(i);
    inputs.Support_Condition = char(data.Support_Condition{i});
    
    result = designPSCBeam(inputs);
    
    % Collect values
    beamWidth(i) = result.beamWidth;
    beamDepth(i) = result.beamDepth;
    span(i) = inputs.Span;
    prestressApplied(i) = result.usedPrestressForce;
    prestressEffective(i) = result.effectivePrestressForce;
    topStress(i) = result.top_Stress;
    bottomStress(i) = result.bottom_Stress;
    transferStress(i) = result.transfer_Stress;
    deflection(i) = result.deflection;
    status(i) = result.failed;
end

% ==== Plot 1: Beam Size vs Span ====
figure;
scatter(span, beamDepth, 60, 'filled');
xlabel('Span (m)');
ylabel('Beam Depth (mm)');
title('Beam Depth vs. Span');
grid on;

% ==== Plot 2: Prestress - Applied vs. Effective ====
figure;
bar([prestressApplied prestressEffective]);
legend('Applied Force (kN)', 'Effective Force (kN)');
xlabel('Beam Index');
ylabel('Force (kN)');
title('Applied vs. Effective Prestress Force');
grid on;

% ==== Plot 3: Stress Comparisons ====
figure;
plot(1:n, topStress, 'r-o', ...
     1:n, bottomStress, 'b-s', ...
     1:n, transferStress, 'g-^');
legend('Top Stress', 'Bottom Stress', 'Transfer Stress');
xlabel('Beam Index');
ylabel('Stress (MPa)');
title('Stress Distribution Across Beams');
grid on;

% ==== Plot 4: Deflection vs Span ====
figure;
scatter(span, deflection, 60, 'filled');
xlabel('Span (m)');
ylabel('Deflection (mm)');
title('Deflection vs. Span');
grid on;

% Assuming you have vectors: topStress, bottomStress, transferStress
numBeams = length(topStress);
beamIndex = 1:numBeams;

% Plot all stress lines
figure;
hold on;
plot(beamIndex, topStress, 'ro-', 'DisplayName', 'Top Stress');
plot(beamIndex, bottomStress, 'bs-', 'DisplayName', 'Bottom Stress');
plot(beamIndex, transferStress, 'g^-', 'DisplayName', 'Transfer Stress');

% Define allowable limits
topLimit = -20;      % top stress must not be < -20
bottomLimit = 20;    % bottom stress must not exceed 20
transferLimit = 10;  % transfer stress must not exceed 10

% Highlight outliers
failTop = find(topStress < topLimit);
failBottom = find(bottomStress > bottomLimit);
failTransfer = find(transferStress > transferLimit);

% Mark failures with black crosses
plot(failTop, topStress(failTop), 'kx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Top Stress Fail');
plot(failBottom, bottomStress(failBottom), 'kx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Bottom Stress Fail');
plot(failTransfer, transferStress(failTransfer), 'kx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Transfer Stress Fail');

% Optional: Add threshold lines
yline(topLimit, '--r', 'Top Stress Limit');
yline(bottomLimit, '--b', 'Bottom Stress Limit');
yline(transferLimit, '--g', 'Transfer Stress Limit');

% Final plot settings
xlabel('Beam Index');
ylabel('Stress (MPa)');
title('Stress Distribution with Outlier Detection');
legend('Location', 'best');
grid on;
