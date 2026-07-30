% Load input data
inputData = readtable('beam_inputs_500.csv');

% Define output columns
outputCols = {'deflection', 'slope', 'beam_width', 'beam_depth', 'top_Stress',
              'bottom_Stress', 'transfer_Stress', 'totalLoss',
              'effectivePrestressForce', 'usedPrestressForce', 'areaSteel'};

% Preallocate output data
outputData = cell(height(inputData), numel(outputCols));

% Run designPSCBeam for all rows
for i = 1:height(inputData)
    inputs.Span = inputData.Span(i);
    inputs.Moment = inputData.Moment(i);
    inputs.Concrete_Grade = inputData.Concrete_Grade(i);
    inputs.Steel_Grade = inputData.Steel_Grade(i);
    inputs.Prestressing_Force = inputData.Prestressing_Force(i);
    inputs.Support_Condition = inputData.Support_Condition{i};

    result = designPSCBeam(inputs);

    outputData(i, :) = {
        result.deflection, result.slope, result.beamWidth, result.beamDepth, ...
        result.top_Stress, result.bottom_Stress, result.transfer_Stress, ...
        result.totalLoss, result.effectivePrestressForce, ...
        result.usedPrestressForce, result.areaSteel
    };
end

% Combine and save
outputData = cell2table(outputData, 'VariableNames', outputCols);
fullData = [inputData, outputData];
writetable(fullData, 'beam_dataset_updated.csv');

% Prepare features
X = fullData(:, {'Span', 'Moment', 'Concrete_Grade', 'Steel_Grade', 'Prestressing_Force'});
X = addFeatures(X, fullData); % Pass fullData to include output features
X = normalizeFeatures(X);

% One-Hot Encoding Support_Condition
supportCondition = categorical(fullData.Support_Condition);
XSupport = dummyvar(supportCondition);
X = [X, array2table(XSupport, 'VariableNames', strcat('Support_', categories(supportCondition)))];

% Loop over each target variable
for outputIdx = 1:numel(outputCols)
    y = fullData.(outputCols{outputIdx});

    % Remove outliers using IQR
    [XClean, yClean] = removeOutliersIQR(X, y);

    % Cross-validation
    cv = cvpartition(size(XClean, 1), 'HoldOut', 0.3);
    XTrain = XClean(training(cv), :); yTrain = yClean(training(cv));
    XTest = XClean(test(cv), :); yTest = yClean(test(cv));

    % Clean targets
    if any(~isreal(yTrain)), yTrain = real(yTrain); end
    if any(isnan(yTrain) | isinf(yTrain))
        validIdx = ~(isnan(yTrain) | isinf(yTrain));
        XTrain = XTrain(validIdx, :); yTrain = yTrain(validIdx);
    end

    % Linear Model
    mdl_lr = fitlm(XTrain, yTrain);

    % Decision Tree with tuning
    tree = fitrtree(XTrain, yTrain, ...
        'OptimizeHyperparameters', {'MaxNumSplits', 'MinLeafSize'}, ...
        'HyperparameterOptimizationOptions', struct('ShowPlots', false, 'Verbose', 0));

    % Random Forest with tuning
    rf_opts = struct('Optimizer', 'bayesopt', 'ShowPlots', false, ...
                     'Verbose', 0, 'MaxObjectiveEvaluations', 30);
    rf_template = templateTree('Reproducible', true);
    mdl_rf = fitrensemble(XTrain, yTrain, ...
        'Method', 'Bag', 'Learners', rf_template, ...
        'OptimizeHyperparameters', {'NumLearningCycles', 'MinLeafSize'}, ...
        'HyperparameterOptimizationOptions', rf_opts);

    % XGBoost
    mdl_xgb = fitrensemble(XTrain, yTrain, 'Method', 'LSBoost', ...
        'OptimizeHyperparameters', 'auto', ...
        'HyperparameterOptimizationOptions', struct('ShowPlots', false, 'Verbose', 0));

    % Predict
    yPred_lr = predict(mdl_lr, XTest);
    yPred_tree = predict(tree, XTest);
    yPred_rf = predict(mdl_rf, XTest);
    yPred_xgb = predict(mdl_xgb, XTest);

    % RMSE and R²
    rmse = @(a, b) sqrt(mean((a - b).^2));
    r2 = @(a, b) 1 - sum((a - b).^2) / sum((a - mean(a)).^2);

    fprintf('\n=== Output: %s ===\n', outputCols{outputIdx});
    fprintf('Linear RMSE: %.4f | R²: %.4f\n', rmse(yTest, yPred_lr), r2(yTest, yPred_lr));
    fprintf('Tree   RMSE: %.4f | R²: %.4f\n', rmse(yTest, yPred_tree), r2(yTest, yPred_tree));
    fprintf('Forest RMSE: %.4f | R²: %.4f\n', rmse(yTest, yPred_rf), r2(yTest, yPred_rf));
    fprintf('XGBoostRMSE: %.4f | R²: %.4f\n', rmse(yTest, yPred_xgb), r2(yTest, yPred_xgb));

    %% === Visualizations ===

    % Residual plots
    figure('Name', ['Residuals - ' outputCols{outputIdx}], 'NumberTitle', 'off');
    subplot(2,2,1);
    residuals_lr = yTest - yPred_lr;
    scatter(yPred_lr, residuals_lr, 'filled');
    xlabel('Predicted (Linear)'); ylabel('Residuals');
    title('Linear Model Residuals'); grid on;

    subplot(2,2,2);
    residuals_tree = yTest - yPred_tree;
    scatter(yPred_tree, residuals_tree, 'filled');
    xlabel('Predicted (Tree)'); ylabel('Residuals');
    title('Decision Tree Residuals'); grid on;

    subplot(2,2,3);
    residuals_rf = yTest - yPred_rf;
    scatter(yPred_rf, residuals_rf, 'filled');
    xlabel('Predicted (RF)'); ylabel('Residuals');
    title('Random Forest Residuals'); grid on;

    subplot(2,2,4);
    residuals_xgb = yTest - yPred_xgb;
    scatter(yPred_xgb, residuals_xgb, 'filled');
    xlabel('Predicted (XGBoost)'); ylabel('Residuals');
    title('XGBoost Residuals'); grid on;

    % Actual vs Predicted plots
    figure('Name', ['Actual vs Predicted - ' outputCols{outputIdx}], 'NumberTitle', 'off');
    hold on; grid on;
    plot(yTest, yPred_lr, 'ro', 'DisplayName', 'Linear');
    plot(yTest, yPred_tree, 'bo', 'DisplayName', 'Tree');
    plot(yTest, yPred_rf, 'go', 'DisplayName', 'RF');
    plot(yTest, yPred_xgb, 'mo', 'DisplayName', 'XGBoost');
    plot([min(yTest) max(yTest)], [min(yTest) max(yTest)], 'k--', 'DisplayName', 'Ideal');
    xlabel('Actual'); ylabel('Predicted');
    legend('Location', 'best');
    title(['Actual vs Predicted - ' outputCols{outputIdx}]);
end

%% === Helper Functions ===

function Xnew = addFeatures(X, fullData)
    X.beamWidth = fullData.beam_width;
    X.beamDepth = fullData.beam_depth;
    X.Span_Moment = X.Span .* X.Moment;
    X.Concrete_Steel = X.Concrete_Grade .* X.Steel_Grade;
    X.Moment_Squared = X.Moment .^ 2;
    X.Span_Cubed = X.Span .^ 3;
    X.Moment_Over_Span = X.Moment ./ X.Span;
    X.Prestress_Ratio = X.Prestressing_Force ./ (X.Concrete_Grade .* X.Span);
    X.I = (X.beamWidth .* (X.beamDepth).^3) / 12;
    X.EI = 38e3 * X.I;
    X.Z = X.beamWidth .* X.beamDepth.^2 / 6;
    X.M_Z = X.Moment ./ X.Z;
    X.Prestress_Z = X.Prestressing_Force ./ X.Z;
    Xnew = X;
end

function Xnorm = normalizeFeatures(X)
    Xnorm = varfun(@(x) (x - min(x)) / (max(x) - min(x)), X);
    Xnorm.Properties.VariableNames = X.Properties.VariableNames;
end

function [X_clean, y_clean] = removeOutliersIQR(X, y)
    data = [X, table(y)];
    Q1 = quantile(table2array(data), 0.25);
    Q3 = quantile(table2array(data), 0.75);
    IQR = Q3 - Q1;
    lower = Q1 - 1.5 * IQR;
    upper = Q3 + 1.5 * IQR;
    outliers = any(table2array(data) < lower | table2array(data) > upper, 2);
    X_clean = X(~outliers, :);
    y_clean = y(~outliers);
    fprintf('Removed %d outliers (IQR)\n', sum(outliers));
end
