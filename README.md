# Low-Field Relaxation Fit

MATLAB tool for fitting low-field NMR relaxation data from simple two-column text or CSV files.

Supports:
- **T2 mono-exponential fitting** from CPMG decay
- **T1 inversion-recovery fitting**
- **T1 saturation-recovery fitting**

The script loads a file containing:
- Column 1: time
- Column 2: signal intensity

It then:
- fits the selected relaxation model,
- plots data and fitted curve,
- computes goodness-of-fit metrics,
- saves figure and results table.

---

## Features

- Simple interactive file selection
- Robust import from `.csv`, `.txt`, or `.dat`
- Automatic sorting and NaN removal
- Nonlinear least-squares fitting when available
- Fallback to `fminsearch` if Optimization Toolbox is unavailable
- Residual plot for diagnostics
- Export of fit figure and CSV summary

---

## Models

### 1. T2 mono-exponential
For CPMG decay:

\[
S(t) = A e^{-t/T_2} + C
\]

### 2. T1 inversion recovery
For inversion-recovery experiments:

\[
S(t) = A - B e^{-t/T_1}
\]

### 3. T1 saturation recovery
For saturation-recovery experiments:

\[
S(t) = A(1 - e^{-t/T_1}) + C
\]

---

## Input format

Each data file should contain at least two numeric columns:

```text
time,signal
10,1250
20,1188
30,1130
...
```

Time units are user-defined for display, typically **ms**.

---

## Usage

1. Open MATLAB
2. Navigate to the `src` folder
3. Edit this line in the script depending on your experiment:

```matlab
fit_type = 'T2';
```

Allowed options:
- `'T2'`
- `'T1_IR'`
- `'T1_SR'`

4. Run:

```matlab
low_field_relaxation_fit
```

5. Select your input data file when prompted

---

## Output

For an input file named:

```text
sample_T2_data.csv
```

the script saves:

- `sample_T2_data_T2_fit.png`
- `sample_T2_data_T2_results.csv`

The results CSV includes:
- fitted parameters
- approximate 95% confidence intervals when available
- R²
- RMSE
- fitted signal and residuals for each point

---

## Example datasets

Example files are included in the `examples/` directory for:
- T2 decay
- T1 inversion recovery
- T1 saturation recovery

---

## Notes

- This version uses **single-exponential** relaxation models.
- For multicomponent systems, a bi-exponential or distributed model may be more appropriate.
- Confidence intervals depend on Jacobian estimation and are best when `lsqcurvefit` is available.

---

## Possible future extensions

- Batch fitting of all files in a folder
- Bi-exponential T2 fitting
- Stretched exponential fitting
- Global fitting across replicates
- Automatic report generation
- Support for Bruker export formats

---

## Author

**Festus M. Slade, PhD**  
MRI Physics / NMR / Quantitative Imaging  
GitHub: [Festus0](https://github.com/Festus0)

---

## Suggested initial release date

Backdated project release for portfolio continuity: **2024-09-01**

---

## License

MIT License
