# EXPLORATORY (not preregistered; human GO 2026-12-04 after the P2R skeptic review, findings 1-2): object-controlled
# fact share for one P2R model, set `correct`, outcome D1. Method fixed before any fit; see results/P2Rexpl/INTERPRETATION.md.
# Model: the frozen P2 formula (analysis/p2/p2_model.R: covariates, carrier fixed effect, (1|relation), (1|frame),
#   (1|rt), (1|fact), (1|ft), (1|fc); no subject term) PLUS (1|ro) (relation:object, answer identity within relation)
#   PLUS (1|oft) (the answer's first token id under the model's tokenizer, across relations).
# Shares on the carrier-averaged scale with relation removed, object terms in the denominator:
#   den = fact + ro + oft + rt + frame + ft + fc/nc + e/nc;  fact_share = fact/den;  object_share = (ro + oft)/den.
# CI: parametric bootMer, nsim n_boot, use.u = FALSE, set.seed(seed), 95% percentile (as the frozen p2_analysis.R).
# Null: parametric bootstrap as the frozen p2_null_fns.R: fit without (1|fact) (keeping ro and oft), simulate n_null
#   datasets (seed), refit the full model, p = (1 + #{null >= observed}) / (1 + successful refits).
# A statistic with > 5% failed bootstrap refits is MISSING (frozen rule).
# Usage: Rscript EXPLORATORY_objnull.R <aug.csv> <out.json> n_boot=1000 n_null=1000 seed=20261121 cores=3 nc=3
suppressPackageStartupMessages({library(lme4); library(jsonlite); library(parallel)})
source("analysis/p2/p2_model.R")
a <- commandArgs(trailingOnly = TRUE); csv <- a[1]; out <- a[2]
kv <- list(n_boot = "1000", n_null = "1000", seed = "20261121", cores = "3", nc = "3")
for (x in a[-(1:2)]) { p <- strsplit(x, "=", fixed = TRUE)[[1]]; kv[[p[1]]] <- p[2] }
nb <- as.integer(kv$n_boot); nn <- as.integer(kv$n_null); seed <- as.integer(kv$seed); cores <- as.integer(kv$cores)
nc <- as.integer(kv$nc)
t0 <- Sys.time()
d <- read.csv(csv, stringsAsFactors = FALSE); d$y <- d$D1; d <- d[!is.na(d$y), ]; d$fact <- d$fact_id
stopifnot(!any(is.na(d$object)), !any(is.na(d$oft)))
d <- p2_prep(d); d$ro <- factor(paste(d$relation, d$object, sep = ":")); d$oft <- factor(d$oft)
COV <- c("n_answer_tokens", "n_subject_tokens", "log_cooc_proxy", "answer_prior")
COV <- COV[sapply(COV, function(v) v %in% names(d) && sd(d[[v]]) > 0)]
stopifnot(nlevels(d$carrier_f) > 1)
add <- function(f) update(f, . ~ . + (1|ro) + (1|oft))
f1 <- add(p2_formula("y", COV, subject = FALSE, carrier = TRUE))
f0 <- add(p2_formula("y", COV, subject = FALSE, carrier = TRUE, fact = FALSE))
shares <- function(m) {
  v <- as.data.frame(VarCorr(m)); v <- setNames(v$vcov, v$grp); g <- function(k) if (k %in% names(v)) unname(v[k]) else 0
  den <- g("fact") + g("ro") + g("oft") + g("rt") + g("frame") + g("ft") + g("fc") / nc + g("Residual") / nc
  c(fact_share = g("fact") / den, object_share = (g("ro") + g("oft")) / den, ro_share = g("ro") / den,
    oft_share = g("oft") / den, wording_share = (g("rt") + g("frame") + g("ft")) / den)
}
w <- character(0)
m1 <- withCallingHandlers(lmer(f1, data = d, REML = TRUE, control = lmerControl(calc.derivs = TRUE)),
                          warning = function(x) { w <<- c(w, conditionMessage(x)); invokeRestart("muffleWarning") })
pt <- shares(m1); vc <- as.data.frame(VarCorr(m1))
cat("point fit done", format(Sys.time() - t0), "\n")
# CI
set.seed(seed)
bt <- bootMer(m1, shares, nsim = nb, type = "parametric", use.u = FALSE, parallel = "multicore", ncpus = cores)$t
ci <- apply(bt, 2, function(x) as.numeric(quantile(x, c(0.025, 0.975), na.rm = TRUE)))
ffrac <- colSums(is.na(bt)) / nrow(bt)
t_boot <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
cat("bootstrap done", t_boot, "s\n")
# null (as frozen p2_null_fns.R)
ctl <- lmerControl(calc.derivs = FALSE)
m1n <- lmer(f1, data = d, REML = TRUE, control = ctl); m0 <- lmer(f0, data = d, REML = TRUE, control = ctl)
obs <- unname(shares(m1n)["fact_share"])
ys <- simulate(m0, nsim = nn, seed = seed)
one <- function(i) tryCatch(unname(shares(refit(m1n, newresp = ys[[i]]))["fact_share"]), error = function(e) NA_real_)
null <- mclapply(seq_len(nn), one, mc.cores = cores, mc.preschedule = TRUE)
null <- vapply(null, function(x) if (is.numeric(x) && length(x) == 1) as.numeric(x) else NA_real_, numeric(1))
ok <- null[!is.na(null)]
t_all <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
status <- if (ffrac["fact_share"] > 0.05) "MISSING: > 5% failed bootstrap refits in fact_share" else
  if (length(ok) < 0.95 * nn) "MISSING: > 5% failed null refits" else "ok"
v0 <- as.data.frame(VarCorr(m0))
res <- list(status_label = "EXPLORATORY", status = status, y = "D1", n_rows = nrow(d), n_facts = length(unique(d$fact)),
            n_ro = nlevels(d$ro), n_oft = nlevels(droplevels(d$oft)), nc = nc, covariates = COV,
            vc = as.list(setNames(vc$vcov, vc$grp)), singular = isSingular(m1), warnings = w,
            point = as.list(pt), boot = list(n_boot = nb, seed = seed, failed_frac = as.list(ffrac),
                                             ci = setNames(lapply(seq_len(ncol(ci)), function(j) ci[, j]), colnames(bt))),
            null = list(n_sim = nn, n_failed = sum(is.na(null)), observed = obs, p = (1 + sum(ok >= obs)) / (1 + length(ok)),
                        null_quantiles = as.list(quantile(ok, c(0.5, 0.95, 0.99, 1))),
                        null_model_vc = as.list(setNames(v0$vcov, v0$grp)), null_model_singular = isSingular(m0)),
            seconds = list(point_plus_boot = t_boot, total = t_all), cores = cores)
writeLines(toJSON(res, auto_unbox = TRUE, digits = NA, na = "null", pretty = TRUE), out)
cat("done", t_all, "s\n")
