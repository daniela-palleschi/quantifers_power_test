# Quantifiers Project Simulation Test

## Overview

This project runs a power simulation to determine how the number of languages included in a cross linguistic quantifier acquisition dataset affects the probability that 0 falls within the 95% credible interval of key model parameters.

The simulation fits 100 Bayesian logistic regression models in total, split into 20 models per value of `n_lang` (number of languages), ranging from 4 to 8. Each model is fit to a freshly simulated dataset at that language count.

## How it works

* The script reads in a simulated dataset and loops through model fits using `map()`.
* Each model is fit by updating a single pre compiled model (`fit_single_check`) with new simulated data, avoiding recompilation for speed.
* After each fit, only the posterior summary is saved as an `.rds` file, not the full model object, to save storage space. The full model structure is saved for just one model per `n_lang`, for diagnostic purposes if needed later.
* Before fitting, the loop checks whether a result file already exists for that iteration and skips it if so. This means the loop is safe to stop and rerun. Models already saved will not be refit or overwritten.
* Once all models have finished, the individual result files are combined into a single data frame for summary tables and visualisation.

## To run

1. Install the `pacman` package in the Console:

   ```r
   install.packages("pacman")
   ```

2. Open `quantifiers_sim_test.Rproj`. This will launch the project in RStudio.

3. Open and run `02-power_quant3.qmd`: Run > Run All (Ctrl+Alt+R).

## Folder structure

| Path | Description |
|---|---|
| `02-power_quant3.qmd` | Main script. Runs the simulation loop and produces summary output. |
| `R/` | Helper functions and variables used in the simulation. |
| `input/` | Contains a simulated dataset, a single model already fit to that dataset, and a summary table from a model fit to the real data. |
| `output/` | Empty by default. Populated with per iteration model summaries as the simulation runs. |

## Notes

* Rerunning the script will not repeat any model fit whose result file already exists in `output/`. Delete a specific `.rds` file if you want that iteration to be refit.
* The `output/` folder is tracked in version control as an empty directory, but its contents (`*.rds` files) are gitignored, since these can grow large across 100 model fits.