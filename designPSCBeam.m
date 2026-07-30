function results = designPSCBeam(inputs)
    % Extract Inputs
    span = inputs.Span;  % in meters
    loadMoment = inputs.Moment;  % in kNm
    fck = inputs.Concrete_Grade;  % in MPa
    fu = inputs.Steel_Grade;  % in MPa
    prestressForce = inputs.Prestressing_Force;  % in kN
    supportCondition = inputs.Support_Condition;

    % Constants
    fci = 0.8 * fck;  
    allowableConcreteStress = 0.45 * fck;  
    allowablePrestressStress = 0.75 * fu;  
    
    % Min dimensions in mm
    minWidth = 150; maxWidth = 600;
    minDepth = 250; maxDepth = 1200;
    
    % Convert moment to N.mm (1 kNm = 1e6 N.mm)
    loadMoment = loadMoment * 1e6;

    % Adjust moment based on support
    switch supportCondition
        case 'SimplySupported'
            designMoment = loadMoment;
        case 'Fixed'
            designMoment = loadMoment / 1.5;
        case 'Cantilever'
            designMoment = loadMoment * 2;
        otherwise
            error('Invalid support condition');
    end

    % Initial Beam Dimension Estimate (in mm)
    %beamDepth = min(max(sqrt(designMoment / (0.138 * fck * minWidth)), minDepth), maxDepth);
    %beamWidth = min(max(0.4 * beamDepth, minWidth), maxWidth); 
    % Beam depth based on span rule (L/10)
    beamDepth = min(span * 1000 / 10, maxDepth);  % span in mm, depth in mm
    beamWidth = min(max(0.4 * beamDepth, minWidth), maxWidth);  

    % Convert prestressForce to N (1 kN = 1e3 N)
    prestressForce_N = prestressForce * 1e3;

    % Area of steel in mm²
    areaSteel = prestressForce_N / (allowablePrestressStress);  

    % ---- Prestress Losses (MPa based) ----
    loss_elastic = 0.5 * fck;
    creep_coeff = 2.0;
    loss_creep = creep_coeff * loss_elastic;
    shrinkage_strain = 0.0003;
    Es= 210; %kN/mm2
    loss_shrinkage = shrinkage_strain * Es *1e3;
    loss_relaxation = 0.05 * fu;
    total_loss = loss_elastic + loss_creep + loss_shrinkage + loss_relaxation;  % MPa

    % Loss in Force = MPa * Area (MPa * mm² = N)
    loss_force = total_loss * areaSteel;

    % Effective Prestress Force
    effectivePrestressForce = prestressForce_N - loss_force;

    % Section properties
    A = beamWidth * beamDepth;  % mm²
    Z = beamWidth * beamDepth^2 / 6;  % mm³

    % Stress Calculations (in MPa)
    cover = 50; % mm
    e= beamDepth/2 -cover; % mm
    sigma_c_top = (effectivePrestressForce / A) + (effectivePrestressForce *e/Z) - (designMoment / Z);
    sigma_c_bottom = (effectivePrestressForce / A) - (effectivePrestressForce * e/Z) + (designMoment / Z);
    sigma_c_transfer = effectivePrestressForce / A;

    % Adjust size if needed
    if sigma_c_transfer > fci
        newDepth = beamDepth * 1.1;
        newWidth = beamWidth * 1.05;
        beamDepth = min(newDepth, maxDepth);
        beamWidth = min(newWidth, maxWidth);
        A = beamWidth * beamDepth;
        Z = beamWidth * beamDepth^2 / 6;
        sigma_c_top = ((effectivePrestressForce / A)) + (effectivePrestressForce*e/Z) - (designMoment / Z);
        sigma_c_bottom = (effectivePrestressForce / A) - (effectivePrestressForce*e/Z) + (designMoment / Z);
        sigma_c_transfer = effectivePrestressForce / A;
    end

    % Deflection & Slope
    span_mm = span * 1e3;  % m to mm
    d_eff = beamDepth - 50;  % Effective depth in mm
    I = (beamWidth * d_eff^3) / 12;  % mm⁴
    %E = 5000 * sqrt(fck) * 1e3;  % MPa to N/mm²
    E = 38 * 1e3;
    EI = E * I;
    
    cover = 50; %mm
    e = beamDepth/2 - cover; %mm

    switch supportCondition
        case 'SimplySupported'
            deflection = ((5 * designMoment * span_mm^2) / (48 * EI)) - ((effectivePrestressForce * e * span_mm^2)/ (8 * EI));  % mm
            slope = ((designMoment * span_mm) / (9.6 * EI)) - ((effectivePrestressForce * e * span_mm)/(2 * EI));  % rad
        case 'Fixed'
            deflection = ((designMoment * span_mm^2) / (384 * EI)) - ((effectivePrestressForce * e * span_mm^2)/ (24 * EI)) ;  % mm
            slope = ((designMoment * span_mm) / (48 * EI));  % rad
        case 'Cantilever'
            deflection = ((designMoment * span_mm^2) / (8 * EI)) - ((effectivePrestressForce * e * span_mm^2)/ (2  * EI));  % mm
            slope = ((designMoment * span_mm) / (2 * EI)) - ((effectivePrestressForce * e * span_mm)/(EI));  % rad
    end

    % Save Results
    results.beamWidth = beamWidth;                    % mm
    results.beamDepth = beamDepth;                    % mm
    results.usedPrestressForce = prestressForce;      % kN
    results.effectivePrestressForce = effectivePrestressForce / 1e3;  % kN
    results.areaSteel = areaSteel;                    % mm²
    results.top_Stress = sigma_c_top;                 % MPa
    results.bottom_Stress = sigma_c_bottom;           % MPa
    results.transfer_Stress = sigma_c_transfer;       % MPa
    results.totalLoss = total_loss;                   % MPa
    results.deflection = deflection;                  % mm
    results.slope = slope;                            % radians
    results.failed = sigma_c_top > allowableConcreteStress || ...
                     sigma_c_bottom > allowableConcreteStress || ...
                     sigma_c_transfer > fci;
end 