# PSC Beam Design & Analysis Automation using MATLAB and Machine Learning

## Overview

This project automates the design and analysis of Prestressed Concrete (PSC) beams based on the provisions of **IS 1343:2012**. The MATLAB program computes beam dimensions, prestressing force, stresses, prestress losses, reinforcement requirements, and serviceability parameters. Additionally, a machine learning model is trained on the generated design dataset to predict PSC beam design outputs.

## Features

- Automated PSC beam design according to IS 1343:2012
- Calculation of beam dimensions
- Effective prestressing force estimation
- Stress analysis at transfer and service stages
- Prestress loss calculation
- Reinforcement area estimation
- Deflection and slope computation
- Automatic generation of training datasets
- Machine Learning model for rapid prediction of design parameters

---

## Project Structure

```
PSC-Beam-Design/
│
├── designPSCBeam.m          # Main PSC beam design function
├── generateDataset.m        # Dataset generation script
├── trainModel.m             # Machine Learning training script
├── predictBeam.m            # Prediction script
├── beam_inputs_500.csv      # Generated dataset
├── README.md
```

---

## Input Parameters

The MATLAB program accepts the following inputs:

- Span Length (m)
- Design Moment (kNm)
- Concrete Grade
- Steel Grade
- Initial Prestressing Force (kN)
- Support Condition

---

## Output Parameters

The program predicts:

- Beam Width
- Beam Depth
- Prestressing Force Used
- Effective Prestressing Force
- Area of Prestressing Steel
- Top Fiber Stress
- Bottom Fiber Stress
- Transfer Stress
- Total Prestress Loss
- Beam Deflection
- Beam Slope

---

## Machine Learning Models

The generated dataset was used to train regression models including:

- Linear Regression
- Decision Tree Regressor
- Random Forest Regressor
- XGBoost Regressor

Performance was evaluated using:

- R² Score
- Mean Absolute Error (MAE)
- Root Mean Square Error (RMSE)

---

## Methodology

1. User enters beam design parameters.
2. MATLAB computes the complete PSC beam design.
3. Multiple design samples are automatically generated.
4. Dataset is exported as CSV.
5. Machine Learning models are trained on the generated dataset.
6. Trained model predicts beam properties for new inputs.

---

## Software Requirements

- MATLAB R2022a or later
- Statistics and Machine Learning Toolbox (optional)

---

## Design Standard

- IS 1343:2012 — Code of Practice for Prestressed Concrete

---

## Future Improvements

- GUI for user-friendly beam design
- Support for multiple beam cross-sections
- Optimization using Genetic Algorithms
- Integration with finite element software
- Web-based deployment

---

## Results

The machine learning models achieved high prediction accuracy for most beam design parameters, enabling rapid estimation of PSC beam properties while reducing repetitive manual calculations.

---

## Author

**Anamika Patel**

Integrated Dual Degree (Civil Engineering)

Indian Institute of Technology (BHU), Varanasi
