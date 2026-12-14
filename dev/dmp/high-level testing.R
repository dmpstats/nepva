# testing the burn-in functionality

base_case <- list(
  model.envstoch = "deterministic", # "betagamma",
  model.demostoch = FALSE,
  model.dd = "nodd",
  model.prodmax = FALSE,
  mbs = NULL,
  afb = 4,
  npop = 1,
  nscen = 2,
  sim.n = 100,
  nburn = 10,
  sim.seed = 100,
  demobase.specify.as.params = FALSE,
  demobase.splitpops = FALSE,
  demobase.splitimmat = TRUE,
  demobase.prod = data.frame(mean = 0.7, sd = 0.1),
  # One row (mean, sd) per immature age, afb rows
  demobase.survimmat = data.frame(
    mean = c(0.80, 0.85, 0.88, 0.90),
    sd = rep(0.03, 4)
  ),
  demobase.survadult = data.frame(mean = 0.92, sd = 0.02),
  inipop.years = 2020,
  inipop.inputformat = "breeding.adults" ,
  inipop.vals = 1000,
  impacts.relative = TRUE,
  impacts.splitpops = FALSE,
  impacts.splitimmat = FALSE,
  impacts.provideses = FALSE,
  impacts.year.start = 2025, # errored with c(2025, 2025)
  impacts.year.end = 2049, # errored with c(2025, 2025)
  impacts.scennames = c("scen_a", "scen_b"),
  impacts.matchscens = TRUE,
  impacts.survadult.mean = 0.01,
  impacts.survimmat.mean = 0.02,
  #impacts.prod.mean = c(0), # errored with defaultNULL
  output.agetype = "breeding.adults",
  output.year.start = 2020,
  output.year.end = 2060,
  silent = TRUE,
  output.raw = FALSE,
  changetablenames = FALSE
)


variants <- list(
  base_case = list(),
  stochastic = list(model.envstoch = "betagamma"),
  init_all = list(
    model.envstoch = "betagamma",
    inipop.inputformat = "all.individuals"
  ),
  init_breedpairs = list(inipop.inputformat = "breeding.pairs"),
  subpops = list(
    npop = 2,
    inipop.vals = c(1000, 900),
    inipop.years = c(2020, 2020)
  ),
  subpops_initall = list(
    npop = 2,
    inipop.vals = c(1000, 900),
    inipop.years = c(2020, 2020),
    inipop.inputformat = "all.individuals"
  ),
  no_burn = list(nburn = 0),
  specified_init_immats = list(
    inipop.splitimmat = TRUE,
    inipop.immatvals = c(100, 100, 100, 100),
    output.agetype = "age.separated",
    silent = FALSE
  ),
  impact_split_pops = list(
    impacts.splitpops = FALSE,
    impacts.survadult.mean = c(0.01, 0.02),
    impacts.survimmat.mean = c(0.03, 0.04)
  ),
  ghost_impact_stoch = list(
    model.envstoch = "betagamma",
    impacts.survadult.mean = 0,
    impacts.survimmat.mean = 0
  ),
  invalid_adult_surv_sd = list(
    model.envstoch = "betagamma",
    demobase.survadult = data.frame(mean = 0.5, sd = 0.3)
  ),
  mbs_lt_prod = list(
    model.envstoch = "betagamma",
    demobase.prod = data.frame(mean = 2, sd = 0.5),
    model.prodmax = TRUE,
    mbs = 1
  )
)


# base case
do.call(nepva.simplescenarios, base_case)


# stochastic
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$stochastic)
)

# initial pop number as all individuals
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$init_all)
)


# initial pop number as breeding pairs
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$init_breedpairs)
)

# subpopulations
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$subpops)
)


# subpopulations with initial all individuals
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$subpops_initall)
)


# no burn-in
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$no_burn)
)

# specified initial immature ages
out <- do.call(
  nepva.fullrun,
  modifyList(base_case, variants$specified_init_immats)
)

out |>
  dplyr::filter(
   Scenario == "baseline" ,
   Year %in% c(2020, 2021)
  ) |>
  dplyr::arrange("Year", "Age")


# impact split across subpopulations
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$impact_split_pops)
)

# ghost impact
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$ghost_impact_stoch)
) |>
  dplyr::filter(
    Year > 2025
  )



do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$invalid_adult_surv_sd)
)

# mbs less than prod
do.call(
  nepva.simplescenarios,
  modifyList(base_case, variants$mbs_lt_prod)
)
