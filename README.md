
<!-- README.md is generated from README.Rmd. Please edit that file -->

# featureflag

<!-- badges: start -->

[![R-CMD-check](https://github.com/szymanskir/featureflag/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/szymanskir/featureflag/actions/workflows/R-CMD-check.yaml)
[![CRAN
status](https://www.r-pkg.org/badges/version/featureflag)](https://CRAN.R-project.org/package=featureflag)
[![CRAN download
status](https://cranlogs.r-pkg.org/badges/grand-total/featureflag)](https://CRAN.R-project.org/package=featureflag)
<!-- badges: end -->

The `featureflag` package provides a feature flag (also called as
feature toggles, feature switches) implementation for R. Feature flags
allow developers to turn functionalities on and off based on
configuration.

If you are interested in learning more about feature flags, check out
those great resources:

- <https://martinfowler.com/articles/feature-toggles.html>
- <https://featureflags.io/>
- <https://en.wikipedia.org/wiki/Feature_toggle>

## Installation

The `featureflag` package is available on CRAN and can be installed
with:

``` r
install.packages("featureflag")
```

Install the development version from [GitHub](https://github.com/) with:

``` r
# install.packages("devtools")
devtools::install_github("szymanskir/featureflag")
```

## Examples

The `featureflag` package currently supports the following types of
feature flags:

| Type | Description | Constructor |
|----|----|----|
| Bool | Simple on and off flags | `create_bool_feature_flag()` |
| Percentage | Flags randomly enabled or disabled based on a configured percentage | `create_percentage_feature_flag()` |
| Time period | Flags enabled during a specified time period | `create_time_period_feature_flag()` |

### Bool feature flags

Bool feature flags are simple on and off flags:

``` r
library(featureflag)

my_feature_flag <- create_bool_feature_flag(TRUE)

if (is_enabled(my_feature_flag)) {
  print("My feature is enabled!")
} else {
  print("My feature is not enabled!")
}
```

### Percentage feature flags

Percentage feature flags are randomly enabled or disabled based on the
configured percentage (a numeric value between `0` and `1`):

``` r
library(featureflag)

percentage_flag <- create_percentage_feature_flag(percentage = 0.5)

if (is_enabled(percentage_flag)) {
  print("My feature is enabled!")
} else {
  print("My feature is not enabled!")
}
```

### Time period feature flags

Time period feature flags are enabled during a specified `POSIXct` time
period (inclusive). Both `from` and `to` boundaries can be set, or
either boundary can be set on its own:

``` r
library(featureflag)

time_period_flag <- create_time_period_feature_flag(
  from = ISOdatetime(2020, 1, 1, 10, 0, 0, tz = "UTC"),
  to = ISOdatetime(2020, 2, 1, 10, 0, 0, tz = "UTC")
)

if (is_enabled(time_period_flag)) {
  print("My feature is enabled!")
} else {
  print("My feature is not enabled!")
}

from_flag <- create_time_period_feature_flag(
  from = ISOdatetime(2020, 1, 1, 10, 0, 0, tz = "UTC")
)

to_flag <- create_time_period_feature_flag(
  to = ISOdatetime(2020, 2, 1, 10, 0, 0, tz = "UTC")
)
```

### if and if/else helpers

`featureflag` provides helpers that allow you to omit boilerplate code
such as `if` or `if/else`. They can be replace by the usage of
`feature_if` or `feature_ifelse` accordingly:

``` r
feature_ifelse(
  my_feature_flag,
  print("My feature is enabled!"),
  print("My feature is not enabled!")
)
```

### Shiny example

The source code of all examples is available in the [examples
folder](https://github.com/szymanskir/featureflag/tree/main/examples) of
the repository.

Feature flags can be especially useful when developing shiny
applications. The example below shows how feature flags can be used to
turn parts application on and off – in this case an extra instance of
the counter module.

``` r
FLAGS <- list(
    extra_counter_flag = create_bool_feature_flag(value = FALSE)
)


ui <- fluidPage(
    counterButton("counter1", "Always Visible Counter"),

    feature_if(FLAGS$extra_counter_flag, {
        counterButton("flagged_counter", "Flagged Counter")
    })
)

server <- function(input, output, session) {
    counterServer("counter1")

    feature_if(FLAGS$extra_counter_flag, {
        counterServer("flagged_counter")
    })
}
```

### Defining feature flags in configuration files

The `featureflag` package can also be used in combination with the
[config](https://CRAN.R-project.org/package=config) package by using the
R code execution feature:

``` yml
default:
  extra_counter_flag: !expr featureflag::create_bool_feature_flag(value = TRUE)

test:
  extra_counter_flag: !expr featureflag::create_bool_feature_flag(value = TRUE)

production:
  extra_counter_flag: !expr featureflag::create_bool_feature_flag(value = FALSE)
```

## Create your own feature flag

You can create feature flags that are turned on based on your own custom
criteria. The procedure on how to define your own feature flag is
presented in [this
tutorial](https://github.com/szymanskir/featureflag/blob/main/docs/define-custom-feature-flags.md)
