# can be used with:
# source(here::here("R", "99_proj_func.R"))

# Document reusable helper functions used across the workflow


vsn_transform <- function(expr_matrix) {
  vsn_fit <- vsn::vsn2(expr_matrix, calib = "none")
  predict(vsn_fit, newdata = expr_matrix)
}
