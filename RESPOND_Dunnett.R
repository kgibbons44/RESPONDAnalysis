# /**** RESPOND FINAL REPORT ****/
# /**** Prepared by: Kristen Gibbons & Renate Le Marsney ****/
# /**** Date initialised: 04/09/2025 ****/
# /**** Purpose: Preparation of RESPOND Final report ****/

# Set working directory - redacted

# Import the library
library(mvtnorm)

############# UNADJUSTED ANALYSIS
# Read the Stata exports
# Beta coefficients
beta_raw_unadj_itt <- read.table(
  "beta_unadj_itt.csv",
  header = TRUE,
  check.names = FALSE
)

# Covariance
cov_raw_unadj_itt <- read.table(
  "cov_unadj_itt.csv",
  header = TRUE,
  row.names = 1,
  check.names = FALSE
)

# Convert the covariance matrix
V_unadj_itt <- as.matrix(cov_raw_unadj_itt)

# Read in the treatment effects
trt_names_unadj_itt <- c(
  "2.scn_rand_alloc_calc",
  "3.scn_rand_alloc_calc"
)

beta_unadj_itt <- as.numeric(beta_raw_unadj_itt[1, trt_names_unadj_itt])

names(beta_unadj_itt) <- trt_names_unadj_itt

# Extract the treatment covariance matrix
V_trt_unadj_itt <- V_unadj_itt[trt_names_unadj_itt, trt_names_unadj_itt]

# Calculate the standard errors
se_unadj_itt <- sqrt(diag(V_trt_unadj_itt))

# Calculate the correlation matrix
R_unadj_itt <- cov2cor(V_trt_unadj_itt)

# Calculate the Wald statistics
z_unadj_itt <- beta_unadj_itt / se_unadj_itt

# Calculate the Dunnett-adjusted p-values
p_dunnett_unadj_itt <- sapply(
  abs(z_unadj_itt),
  function(x)
    as.numeric(
      1 - pmvnorm(
        lower = rep(-x, 2),
        upper = rep(x, 2),
        corr = R_unadj_itt
      )
    )
)

# Calculate the simultaneous 95% confidence intervals
alpha <- 0.05

crit_unadj_itt <- uniroot(
  function(c)
    as.numeric(
      pmvnorm(
        lower = rep(-c, 2),
        upper = rep(c, 2),
        corr = R_unadj_itt
      )
    ) - (1 - alpha),
  interval = c(1, 5)
)$root

lower_unadj_itt <- beta_unadj_itt - crit_unadj_itt * se_unadj_itt
upper_unadj_itt <- beta_unadj_itt + crit_unadj_itt * se_unadj_itt

# Output the results
results_unadj_itt <- data.frame(
  Comparison = c(
    "Hydrocortisone vs Standard Care",
    "Vitamin C + Hydrocortisone vs Standard Care"
  ),
  Estimate_unadj_itt = beta_unadj_itt,
  Lower95Sim_unadj_itt = lower_unadj_itt,
  Upper95Sim_unadj_itt = upper_unadj_itt,
  Dunnett_P_unadj_itt = p_dunnett_unadj_itt
)

print(results_unadj_itt)

write.csv(
  results_unadj_itt,
  "RESPOND_Dunnett_results_unadj_itt.csv",
  row.names = FALSE
)

cat("\n")
cat("Dunnett critical value:", round(crit_unadj_itt, 4), "\n")
cat("Results written to RESPOND_Dunnett_results_unadj_itt.csv\n")


############# ADJUSTED ANALYSIS
# Read the Stata exports
# Beta coefficients
beta_raw_adj_itt <- read.table(
  "beta_adj_itt.csv",
  header = TRUE,
  check.names = FALSE
)

# Covariance
cov_raw_adj_itt <- read.table(
  "cov_adj_itt.csv",
  header = TRUE,
  row.names = 1,
  check.names = FALSE
)

# Convert the covariance matrix
V_adj_itt <- as.matrix(cov_raw_adj_itt)

# Read in the treatment effects
trt_names_adj_itt <- c(
  "2.scn_rand_alloc_calc",
  "3.scn_rand_alloc_calc"
)

beta_adj_itt <- as.numeric(beta_raw_adj_itt[1, trt_names_adj_itt])

names(beta_adj_itt) <- trt_names_adj_itt

# Extract the treatment covariance matrix
V_trt_adj_itt <- V_adj_itt[trt_names_adj_itt, trt_names_adj_itt]

# Calculate the standard errors
se_adj_itt <- sqrt(diag(V_trt_adj_itt))

# Calculate the correlation matrix
R_adj_itt <- cov2cor(V_trt_adj_itt)

# Calculate the Wald statistics
z_adj_itt <- beta_adj_itt / se_adj_itt

# Calculate the Dunnett-adjusted p-values
p_dunnett_adj_itt <- sapply(
  abs(z_adj_itt),
  function(x)
    as.numeric(
      1 - pmvnorm(
        lower = rep(-x, 2),
        upper = rep(x, 2),
        corr = R_adj_itt
      )
    )
)

# Calculate the simultaneous 95% confidence intervals
alpha <- 0.05

crit_adj_itt <- uniroot(
  function(c)
    as.numeric(
      pmvnorm(
        lower = rep(-c, 2),
        upper = rep(c, 2),
        corr = R_adj_itt
      )
    ) - (1 - alpha),
  interval = c(1, 5)
)$root

lower_adj_itt <- beta_adj_itt - crit_adj_itt * se_adj_itt
upper_adj_itt <- beta_adj_itt + crit_adj_itt * se_adj_itt

# Output the results
results_adj_itt <- data.frame(
  Comparison = c(
    "Hydrocortisone vs Standard Care",
    "Vitamin C + Hydrocortisone vs Standard Care"
  ),
  Estimate_adj_itt = beta_adj_itt,
  Lower95Sim_adj_itt = lower_adj_itt,
  Upper95Sim_adj_itt = upper_adj_itt,
  Dunnett_P_adj_itt = p_dunnett_adj_itt
)

print(results_adj_itt)

write.csv(
  results_adj_itt,
  "RESPOND_Dunnett_results_adj_itt.csv",
  row.names = FALSE
)

cat("\n")
cat("Dunnett critical value:", round(crit_adj_itt, 4), "\n")
cat("Results written to RESPOND_Dunnett_results_adj_itt.csv\n")

############# UNADJUSTED PP ANALYSIS
# Read the Stata exports
# Beta coefficients
beta_raw_unadj_pp <- read.table(
  "beta_unadj_pp.csv",
  header = TRUE,
  check.names = FALSE
)

# Covariance
cov_raw_unadj_pp <- read.table(
  "cov_unadj_pp.csv",
  header = TRUE,
  row.names = 1,
  check.names = FALSE
)

# Convert the covariance matrix
V_unadj_pp <- as.matrix(cov_raw_unadj_pp)

# Read in the treatment effects
trt_names_unadj_pp <- c(
  "2.per_protocol_alloc",
  "3.per_protocol_alloc"
)

beta_unadj_pp <- as.numeric(beta_raw_unadj_pp[1, trt_names_unadj_pp])

names(beta_unadj_pp) <- trt_names_unadj_pp

# Extract the treatment covariance matrix
V_trt_unadj_pp <- V_unadj_pp[trt_names_unadj_pp, trt_names_unadj_pp]

# Calculate the standard errors
se_unadj_pp <- sqrt(diag(V_trt_unadj_pp))

# Calculate the correlation matrix
R_unadj_pp <- cov2cor(V_trt_unadj_pp)

# Calculate the Wald statistics
z_unadj_pp <- beta_unadj_pp / se_unadj_pp

# Calculate the Dunnett-adjusted p-values
p_dunnett_unadj_pp <- sapply(
  abs(z_unadj_pp),
  function(x)
    as.numeric(
      1 - pmvnorm(
        lower = rep(-x, 2),
        upper = rep(x, 2),
        corr = R_unadj_pp
      )
    )
)

# Calculate the simultaneous 95% confidence intervals
alpha <- 0.05

crit_unadj_pp <- uniroot(
  function(c)
    as.numeric(
      pmvnorm(
        lower = rep(-c, 2),
        upper = rep(c, 2),
        corr = R_unadj_pp
      )
    ) - (1 - alpha),
  interval = c(1, 5)
)$root

lower_unadj_pp <- beta_unadj_pp - crit_unadj_pp * se_unadj_pp
upper_unadj_pp <- beta_unadj_pp + crit_unadj_pp * se_unadj_pp

# Output the results
results_unadj_pp <- data.frame(
  Comparison = c(
    "Hydrocortisone vs Standard Care",
    "Vitamin C + Hydrocortisone vs Standard Care"
  ),
  Estimate_unadj_pp = beta_unadj_pp,
  Lower95Sim_unadj_pp = lower_unadj_pp,
  Upper95Sim_unadj_pp = upper_unadj_pp,
  Dunnett_P_unadj_pp = p_dunnett_unadj_pp
)

print(results_unadj_pp)

write.csv(
  results_unadj_pp,
  "RESPOND_Dunnett_results_unadj_pp.csv",
  row.names = FALSE
)

cat("\n")
cat("Dunnett critical value:", round(crit_unadj_pp, 4), "\n")
cat("Results written to RESPOND_Dunnett_results_unadj_pp.csv\n")


############# UDADJUSTED PP ANALYSIS
# Read the Stata exports
# Beta coefficients
beta_raw_adj_pp <- read.table(
  "beta_adj_pp.csv",
  header = TRUE,
  check.names = FALSE
)

# Covariance
cov_raw_adj_pp <- read.table(
  "cov_adj_pp.csv",
  header = TRUE,
  row.names = 1,
  check.names = FALSE
)

# Convert the covariance matrix
V_adj_pp <- as.matrix(cov_raw_adj_pp)

# Read in the treatment effects
trt_names_adj_pp <- c(
  "2.per_protocol_alloc",
  "3.per_protocol_alloc"
)

beta_adj_pp <- as.numeric(beta_raw_adj_pp[1, trt_names_adj_pp])

names(beta_adj_pp) <- trt_names_adj_pp

# Extract the treatment covariance matrix
V_trt_adj_pp <- V_adj_pp[trt_names_adj_pp, trt_names_adj_pp]

# Calculate the standard errors
se_adj_pp <- sqrt(diag(V_trt_adj_pp))

# Calculate the correlation matrix
R_adj_pp <- cov2cor(V_trt_adj_pp)

# Calculate the Wald statistics
z_adj_pp <- beta_adj_pp / se_adj_pp

# Calculate the Dunnett-adjusted p-values
p_dunnett_adj_pp <- sapply(
  abs(z_adj_pp),
  function(x)
    as.numeric(
      1 - pmvnorm(
        lower = rep(-x, 2),
        upper = rep(x, 2),
        corr = R_adj_pp
      )
    )
)

# Calculate the simultaneous 95% confidence intervals
alpha <- 0.05

crit_adj_pp <- uniroot(
  function(c)
    as.numeric(
      pmvnorm(
        lower = rep(-c, 2),
        upper = rep(c, 2),
        corr = R_adj_pp
      )
    ) - (1 - alpha),
  interval = c(1, 5)
)$root

lower_adj_pp <- beta_adj_pp - crit_adj_pp * se_adj_pp
upper_adj_pp <- beta_adj_pp + crit_adj_pp * se_adj_pp

# Output the results
results_adj_pp <- data.frame(
  Comparison = c(
    "Hydrocortisone vs Standard Care",
    "Vitamin C + Hydrocortisone vs Standard Care"
  ),
  Estimate_adj_pp = beta_adj_pp,
  Lower95Sim_adj_pp = lower_adj_pp,
  Upper95Sim_adj_pp = upper_adj_pp,
  Dunnett_P_adj_pp = p_dunnett_adj_pp
)

print(results_adj_pp)

write.csv(
  results_adj_pp,
  "RESPOND_Dunnett_results_adj_pp.csv",
  row.names = FALSE
)

cat("\n")
cat("Dunnett critical value:", round(crit_adj_pp, 4), "\n")
cat("Results written to RESPOND_Dunnett_results_adj_pp.csv\n")
