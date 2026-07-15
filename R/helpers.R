# simulation functions

simulate_responses <- function(df_design, params) {
  p <- setNames(params$draw, params$term)
  
  # build model matrix from the contrast-coded factors
  mm <- model.matrix(
    ~ quantifier * age_group + correct_response,
    data = df_design
  )
  
  # rename model matrix columns to match params$term
  colnames(mm) <- colnames(mm) |>
    str_replace_all("quantifier2-1", "quantifier2M1") |>
    str_replace_all("quantifier3-2", "quantifier3M2") |>
    str_replace_all("^\\(Intercept\\)$", "Intercept")
  
  # compute linear predictor using only terms present in both
  shared_terms <- intersect(names(p), colnames(mm))
  eta <- mm[, shared_terms] %*% p[shared_terms]
  
  df_design |>
    mutate(
      eta        = as.vector(eta),
      prob       = plogis(eta),
      accuracy_n = rbinom(n(), 1, prob)
    )
}

# draw one parameter set from a widened posterior
draw_params <- function(tbl_quant3_posteriors, inflation = 1.5) {
  tbl_quant3_posteriors |>
    rowwise() |>
    mutate(draw = rnorm(1, mean = post_mean, sd = post_sd * inflation)) |>
    select(term, draw)
}

# format brm output for reporting
fmt_brm <- function(tidy_obj, param, digits = 2, prob = FALSE) {
  row <- tidy_obj |> dplyr::filter(term == param)
  
  est  <- row$estimate
  lo   <- row$conf.low
  hi   <- row$conf.high
  
  if (prob) {
    est <- plogis(est)
    lo  <- plogis(lo)
    hi  <- plogis(hi)
    digits <- max(digits, 3)  # probabilities need more decimal places
  }
  
  glue::glue(
    "$\\beta$ = {round(est, digits)}, ",
    "95% CI [{round(lo, digits)}, {round(hi, digits)}]"
  )
}

# extract sampler settings from a brms model
fmt_brm_settings <- function(model) {
  s <- model$fit@sim
  glue::glue(
    "{s$chains} chains, each with {s$iter} iterations ",
    "({s$warmup} warmup, {s$iter - s$warmup} post-warmup)"
  )
}

simulate_design <- function(n_languages, n_per_group = 30) {
  languages <- paste0("lang_", seq_len(n_languages))
  
  crossing(
    language  = languages,
    age_group = age_groups,
    part_num  = seq_len(n_per_group)
  ) |>
    mutate(part_id = paste0(language, "_", age_group, "_", part_num)) |>
    select(-part_num) |>
    cross_join(df_object_condition) |>
    group_by(part_id) |>
    mutate(
      trial_order   = sample(n()),
      trial_order_z = as.numeric(scale(trial_order))
    ) |>
    ungroup()
}

# extract and format a single prior from a brms model
fmt_prior <- function(model, class_name, coef_name = "") {
  p <- model |>
    brms::prior_summary() |>
    as_tibble()
  
  if (coef_name == "") {
    row <- p |> dplyr::filter(class == class_name, coef == "", prior != "")
  } else {
    row <- p |> dplyr::filter(class == class_name, coef == coef_name, prior != "")
  }
  
  prior_string <- as.character(row$prior[1])
  
  stringr::str_replace_all(
    prior_string,
    "([0-9]+\\.[0-9]+)",
    function(m) sprintf("%.2f", as.numeric(m))
  )
}

# report max Rhat and min bulk ESS across fixed effects
fmt_brm_convergence <- function(draws_obj, params) {
  sub <- draws_obj |> dplyr::filter(variable %in% params)
  glue::glue(
    "max $\\hat{{R}}$ = {round(max(sub$rhat, na.rm = TRUE), 3)}, ",
    "min bulk ESS = {round(min(sub$ess_bulk, na.rm = TRUE), 0)}"
  )
}

# extract any single ran_pars row by group and term
fmt_brm_re <- function(tidy_obj, group_name, term_name, digits = 2) {
  row <- tidy_obj |>
    dplyr::filter(
      effect == "ran_pars",
      group == group_name,
      term  == term_name
    )
  glue::glue(
    "{round(row$estimate, digits)}, ",
    "95% CI [{round(row$conf.low, digits)}, {round(row$conf.high, digits)}]"
  )
}

# extract contrast matrix for a factor from a fitted brms model
fmt_contrasts <- function(model, var) {
  k <- attr(model$data[[var]], "contrasts")
  if (is.null(k)) stop(paste("No contrasts found for", var))
  k
}

make_table <- function(data, title, footnote = NULL) {
  if (knitr::is_latex_output()) {
    
    # format CI column
    data <- data |>
      mutate(
        across(where(is.double), \(x) round(x, 2)),
        CI = glue::glue("[{CI_low}, {CI_high}]")
      ) |>
      select(-CI_low, -CI_high)
    
    tbl <- data |>
      kableExtra::kbl(
        caption   = title,
        booktabs  = TRUE,
        col.names = c("Parameter", "β", "SE", "95% CI", "R̂", "Bulk ESS", "Tail ESS"),
        align     = c("l", rep("r", ncol(data) - 1))
      ) |>
      kableExtra::kable_styling(
        latex_options = c("hold_position", "scale_down")
      )
    
    if (!is.null(footnote)) {
      tbl <- tbl |> kableExtra::footnote(general = footnote)
    }
    
    tbl
    
  } else {
    
    tbl <- data |>
      gt::gt() |>
      gt::tab_header(title = title) |>
      gt::cols_label(
        Parameter = "Parameter",
        Estimate  = "β",
        Est.Error = "SE",
        CI_low    = "2.5%",
        CI_high   = "97.5%",
        Rhat      = "R̂",
        Bulk_ESS  = "Bulk ESS",
        Tail_ESS  = "Tail ESS"
      ) |>
      gt::fmt_number(
        columns  = c(Estimate, Est.Error, CI_low, CI_high, Rhat),
        decimals = 2
      ) |>
      gt::fmt_integer(columns = c(Bulk_ESS, Tail_ESS)) |>
      gt::cols_merge(
        columns = c(CI_low, CI_high),
        pattern = "[{1}, {2}]"
      ) |>
      gt::cols_label(CI_low = "95% CI")
    
    if (!is.null(footnote)) {
      tbl <- tbl |> gt::tab_footnote(footnote)
    }
    
    tbl
    
  }
}

# format emmeans output
fmt_emm <- function(emm_summary, group_var, group_val, digits = 2, group_var2 = NULL, group_val2 = NULL) {
  row <- as.data.frame(emm_summary) |>
    dplyr::filter(.data[[group_var]] == group_val)
  
  if (!is.null(group_var2)) {
    row <- row |> dplyr::filter(.data[[group_var2]] == group_val2)
  }
  
  est <- if ("emmean" %in% names(row)) row$emmean else row$estimate
  
  glue::glue(
    "$\\beta$ = {round(est, digits)}, ",
    "95% CI [{round(row$lower.HPD, digits)}, {round(row$upper.HPD, digits)}]"
  )
}

