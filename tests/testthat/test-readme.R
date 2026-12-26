extract_r_code_blocks <- function(path) {
  lines <- readLines(path, warn = FALSE)
  fence_starts <- grep("^```\\s*r\\s*$", lines)
  fence_ends <- grep("^```\\s*$", lines)

  vapply(fence_starts, function(start) {
    end <- fence_ends[fence_ends > start][1]
    if (is.na(end) || end <= start + 1L) {
      return("")
    }
    paste(lines[seq.int(start + 1L, end - 1L)], collapse = "\n")
  }, character(1))
}

test_that("README documents runnable examples for percentage and time period feature flags", {
  readme_files <- c(
    testthat::test_path("..", "..", "README.Rmd"),
    testthat::test_path("..", "..", "README.md")
  )
  skip_if_not(all(file.exists(readme_files)), "README files are only available in source checkout")

  constructors <- c(
    "create_percentage_feature_flag",
    "create_time_period_feature_flag"
  )

  for (readme_path in readme_files) {
    code_blocks <- extract_r_code_blocks(readme_path)

    for (constructor in constructors) {
      matching_blocks <- code_blocks[grepl(constructor, code_blocks, fixed = TRUE)]
      expect_gt(length(matching_blocks), 0)

      for (block in matching_blocks) {
        eval_env <- new.env(parent = globalenv())
        expect_no_error(
          utils::capture.output(eval(parse(text = block), envir = eval_env))
        )
      }
    }
  }
})
