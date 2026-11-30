# Burn-in array has dimensions [1, npop, nburn, sim.n, na]
make_burned <- function(npop = 2, nburn = 3, sim.n = 4, na = 4, seed = 8143) {
  set.seed(seed)
  array(
    sample(50:500, 1 * npop * nburn * sim.n * na, replace = TRUE),
    dim = c(1, npop, nburn, sim.n, na)
  )
}

test_that("all.individuals preserves total across ages", {
  vals <- c(1000, 2575)
  out <- inits.burned(
    make_burned(),
    inipop.vals = vals,
    inipop.inputformat = "all.individuals"
  )

  expect_equal(dim(out), c(4, 4, 2))
  totals <- apply(out, c(2, 3), sum)
  expect_true(all(totals[, 1] == vals[1]))
  expect_true(all(totals[, 2] == vals[2]))
  expect_true(all(out == round(out)))
})

test_that("breeding.adults preserves final age class count", {
  vals <- c(300, 777)
  out <- inits.burned(
    make_burned(),
    inipop.vals = vals,
    inipop.inputformat = "breeding.adults"
  )

  na <- dim(out)[1]
  expect_true(all(out[na, , 1] == vals[1]))
  expect_true(all(out[na, , 2] == vals[2]))
  expect_true(all(out == round(out)))
})

test_that("breeding.pairs gives twice as many breeders as pairs", {
  vals <- c(150, 389)
  out <- inits.burned(
    make_burned(),
    inipop.vals = vals,
    inipop.inputformat = "breeding.pairs"
  )

  na <- dim(out)[1]
  expect_true(all(out[na, , 1] == 2 * vals[1]))
  expect_true(all(out[na, , 2] == 2 * vals[2]))
})

test_that("age structure follows burn-in proportions", {
  burned <- make_burned()
  out <- inits.burned(
    burned,
    inipop.vals = c(10000, 10000),
    inipop.inputformat = "all.individuals"
  )

  # age dist in the final burn-in array for the 1st subpopulation and 1st simulation
  final <- burned[1, 1, dim(burned)[3], 1, ]
  # compare the age distribution in the output to the final burn-in distribution
  expect_equal(out[, 1, 1] / sum(out[, 1, 1]), final / sum(final), tolerance = 1e-3)
})

test_that("invalid input format and zero burn-in counts are rejected", {
  expect_error(
    inits.burned(make_burned(), inipop.vals = c(1, 1), inipop.inputformat = "bad")
  )

  burned <- make_burned()
  burned[1, 1, dim(burned)[3], 1, 1] <- 0
  expect_error(
    inits.burned(
      burned,
      inipop.vals = c(100, 100),
      inipop.inputformat = "all.individuals"
    ),
    "Zero values"
  )
})
