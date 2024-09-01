# Method Notes

## Overview

This repository provides a lightweight MATLAB implementation for fitting low-field NMR relaxation curves from exported numerical data.

The intended use case is rapid analysis of:
- CPMG T2 data
- inversion-recovery T1 data
- saturation-recovery T1 data

## Fitting approach

The script uses nonlinear curve fitting to estimate model parameters by minimizing the sum of squared residuals between measured and predicted signal values.

Preferred fitting backend:
- `lsqcurvefit` if available

Fallback:
- `fminsearch`

## Model assumptions

### T2 mono-exponential
Assumes a single dominant relaxation compartment:

\[
S(t) = A e^{-t/T_2} + C
\]

### T1 inversion recovery
Assumes a standard inversion-recovery signal recovery form:

\[
S(t) = A - B e^{-t/T_1}
\]

### T1 saturation recovery
Assumes saturation-recovery signal growth:

\[
S(t) = A(1 - e^{-t/T_1}) + C
\]

## Limitations

This implementation does not currently support:
- multiexponential fitting
- regularized inverse Laplace transforms
- uncertainty propagation beyond approximate confidence intervals
- direct parsing of vendor-specific raw formats

## Recommended practice

- Visually inspect residuals after fitting
- Confirm that the selected model is physically appropriate
- Avoid over-interpreting single-exponential fits in heterogeneous samples
- Use consistent time units across all files in a project

## Future directions

- batch-processing workflows
- biexponential and stretched-exponential models
- automated QC flags
- publication-ready PDF summaries
