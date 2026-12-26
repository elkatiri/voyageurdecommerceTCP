library(testthat)
library(shiny)

test_that("Shiny UI and helper functions load correctly", {
  source("R/ui.R", local = TRUE)
  expect_true(exists("ui"))
  expect_true(exists("accueil_ui"))
  expect_true(exists("donnees_ui"))
  expect_true(exists("simulation_ui"))
  expect_true(exists("resultats_ui"))
  expect_true(exists("comparaison_ui"))

  # Test stat_block helper
  sb <- stat_block("Test Label", "123", note = "Note", tone = "success")
  expect_true(!is.null(sb))
})
