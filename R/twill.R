# =============================================================================
# Twill: house style for R output: colors, palettes, ggplot theme, and tables
# -----------------------------------------------------------------------------
# Source this file in a deck's setup chunk:
#
#   source("R/twill.R")
#
# Inside a Quarto chunk, paths are relative to the .qmd, so this finds the R
# folder that sits beside the deck. That holds wherever the deck folder lives
# in a larger project (for example root/reports/my-deck/). Do not wrap the
# path in here(): here() points at the project root, not at the deck.
#
# It reads _brand.yml so plots and tables use the same colors as the slides
# (see "Colors" below for how it finds the file). Running it also sets the
# default ggplot theme.
#
# What it gives you:
#   brand_color()                      one or more brand colors by name
#   twill_pal()                        a palette as a vector of hex codes
#   scale_fill_twill(), scale_color_twill()        discrete scales
#   scale_fill_twill_c(), scale_color_twill_c()    continuous scales
#   theme_twill()                      the plot theme (light or dark slides)
#   twill_table()                      the house data table
#
# Requires: ggplot2, tinytable, yaml, stringr
# Recommended: hrbrthemes (the plot theme falls back to theme_minimal without it)
#
# This file overlaps with R/tweed.R in the Tweed report format. Both will move
# into one R package; until then, keep shared changes in step by hand.
# =============================================================================

library(ggplot2)
library(tinytable)

# `%||%` is built into R 4.4+; define it for older versions.
if (!exists("%||%", baseenv())) `%||%` <- function(x, y) if (is.null(x)) y else x


# -----------------------------------------------------------------------------
# Colors
# -----------------------------------------------------------------------------
# One source of truth: _brand.yml. Add or change a color there, and the slides
# (SCSS) and the plots (R) both pick it up.
#
# FINDING _brand.yml
# A deck usually lives in a subfolder of a project (root/reports/my-deck/), so
# the file cannot be assumed to sit at the project root. It is looked for in
# three places, in this order:
#
#   1. The path in options(twill.brand = "path/to/_brand.yml"), if you set
#      one before sourcing this file.
#   2. The working directory, then each folder above it. While a deck renders,
#      the working directory is the deck's folder, so this finds the deck's
#      own _brand.yml first and a project-wide one at the root otherwise.
#   3. The folder above this file (the deck folder, when this file is in the
#      deck's R folder). This covers sourcing it from the console, where the
#      working directory is the project root.

# The path of this file while it is being sourced, or NULL if it was run some
# other way (pasted into the console, for example). source() keeps the path
# in a variable called `ofile` in its own frame; knitr adds frames on top, so
# search from the most recent frame back.
twill_this_file <- function() {
  for (i in rev(seq_len(sys.nframe()))) {
    ofile <- sys.frame(i)$ofile
    if (!is.null(ofile)) return(normalizePath(ofile))
  }
  NULL
}

# Look for `filename` in `start`, then in each folder above it.
twill_find_up <- function(filename, start = getwd()) {
  dir <- normalizePath(start)
  repeat {
    candidate <- file.path(dir, filename)
    if (file.exists(candidate)) return(candidate)
    parent <- dirname(dir)
    if (parent == dir) return(NULL)   # reached the top of the file system
    dir <- parent
  }
}

twill_find_brand <- function(this_file = twill_this_file()) {
  chosen <- getOption("twill.brand")
  if (!is.null(chosen)) {
    if (!file.exists(chosen)) stop("options(twill.brand) points to a missing file: ", chosen)
    return(normalizePath(chosen))
  }

  found <- twill_find_up("_brand.yml")
  if (!is.null(found)) return(found)

  if (!is.null(this_file)) {
    beside <- file.path(dirname(dirname(this_file)), "_brand.yml")
    if (file.exists(beside)) return(beside)
  }

  stop(
    "Could not find _brand.yml in ", getwd(), " or any folder above it. ",
    "Set options(twill.brand = \"path/to/_brand.yml\") before sourcing twill.R."
  )
}

# Kept so you can check which file was used: print(twill_brand_path).
twill_brand_path <- twill_find_brand()

twill_brand <- yaml::read_yaml(twill_brand_path)

twill_colors <- unlist(twill_brand$color$palette, use.names = TRUE)

# brand_color("plum") returns "#463752". Accepts a vector of names and stops
# on a name that isn't in the palette, so a typo can't silently draw black.
brand_color <- function(name) {
  unknown <- setdiff(name, names(twill_colors))
  if (length(unknown) > 0) {
    stop("Unknown brand color: ", paste(unknown, collapse = ", "))
  }
  unname(twill_colors[name])
}

# A brand ROLE (background, foreground, dark, light, primary, ...) as a hex
# code. In _brand.yml a role is either a palette name or a hex code; this
# resolves both. Used by the theme so plots follow the same roles as the SCSS.
brand_role <- function(role) {
  value <- twill_brand$color[[role]]
  if (is.null(value)) stop("_brand.yml has no color role: ", role)
  if (value %in% names(twill_colors)) unname(twill_colors[value]) else value
}


# -----------------------------------------------------------------------------
# Palettes
# -----------------------------------------------------------------------------
# Each palette is a short list of anchor colors, by brand name. twill_pal()
# returns the anchors themselves or, when you ask for a different number of
# colors, a smooth ramp through them.
#
#   categorical  Unordered groups. Red highlights, plum carries, honey is a
#                third accent. Use the colors in order; do not ramp.
#   sequential   Low to high: background through the plums to near-black.
#   diverging    Two poles around the background color: charcoal vs. red.
#   likert       Agreement scales: rust (disagree), sand (neutral), green
#                (agree). Five hand-picked steps, so a 5-point scale gets
#                them exactly; other lengths are ramped.
#
# A project with a different _brand.yml palette edits the names here.

twill_palettes <- list(
  categorical = c("red", "plum", "mauve", "honey", "charcoal"),
  sequential  = c("warm-white", "mauve", "plum", "charcoal"),
  diverging   = c("charcoal", "plum", "warm-white", "red"),
  likert      = c("rust", "rust-light", "sand", "green-light", "green")
)

# twill_pal("likert", 5) returns five colors from rust to green.
# twill_pal("categorical") returns the five categorical colors.
#
#   n          how many colors. NULL returns the anchors as they are.
#   reverse    TRUE flips the order.
twill_pal <- function(palette = "categorical", n = NULL, reverse = FALSE) {
  if (!palette %in% names(twill_palettes)) {
    stop(
      "Unknown palette: ", palette,
      ". Choose one of: ", paste(names(twill_palettes), collapse = ", ")
    )
  }
  anchors <- brand_color(twill_palettes[[palette]])

  colors <- if (is.null(n) || n == length(anchors)) {
    anchors
  } else if (palette == "categorical") {
    if (n > length(anchors)) {
      stop("The categorical palette has ", length(anchors), " colors; ", n, " were requested.")
    }
    anchors[seq_len(n)]
  } else {
    grDevices::colorRampPalette(anchors)(n)
  }

  if (reverse) rev(colors) else colors
}

# Discrete scales. `palette` is any name in twill_palettes; ramped palettes
# stretch to the number of groups in the data.
#
#   ggplot(df, aes(x, y, fill = segment)) + geom_col() + scale_fill_twill()
#   ... + scale_fill_twill("likert")       # for a 5-point agreement scale
scale_fill_twill <- function(palette = "categorical", reverse = FALSE, ...) {
  twill_discrete_scale("fill", palette, reverse, ...)
}

scale_color_twill <- function(palette = "categorical", reverse = FALSE, ...) {
  twill_discrete_scale("colour", palette, reverse, ...)
}

# The shared builder behind the two discrete scales. ggplot2 before 3.5.0
# requires a `scale_name` argument that later versions deprecate, so it is
# passed only where it is needed.
twill_discrete_scale <- function(aesthetic, palette, reverse, ...) {
  args <- list(
    aesthetics = aesthetic,
    palette = function(n) twill_pal(palette, n, reverse),
    ...
  )
  if (utils::packageVersion("ggplot2") < "3.5.0") args$scale_name <- "twill"
  do.call(discrete_scale, args)
}

# Continuous scales (heatmaps, gradients).
#
#   ... + scale_fill_twill_c()               # sequential
#   ... + scale_fill_twill_c("diverging")    # centered on the background color
scale_fill_twill_c <- function(palette = "sequential", reverse = FALSE, ...) {
  scale_fill_gradientn(colours = twill_pal(palette, reverse = reverse), ...)
}

scale_color_twill_c <- function(palette = "sequential", reverse = FALSE, ...) {
  scale_color_gradientn(colours = twill_pal(palette, reverse = reverse), ...)
}

# Highlight one category and mute the rest: a named vector for
# scale_fill_manual(values = ...).
#
#   scale_fill_manual(values = twill_highlight(df$brand, "Acme"))
twill_highlight <- function(categories, highlight,
                            color = "red", base = "plum") {
  categories <- unique(as.character(categories))
  values <- stats::setNames(rep(brand_color(base), length(categories)), categories)
  values[highlight] <- brand_color(color)
  values
}


# -----------------------------------------------------------------------------
# ggplot theme
# -----------------------------------------------------------------------------
# hrbrthemes::theme_ipsum in the house sans-serif, with the plot background
# matched to the slide so a chart sits on the slide without a visible box.
#
#   theme_twill()              for light slides (the default, set below)
#   theme_twill(dark = TRUE)   for charts on statement, dark, or title slides
#
# Conventions used with it in the decks:
#   - the slide title states the finding; the plot title names the measure
#   - one highlight color per chart (red); everything else in the plums
#   - colors from brand_color() and twill_pal(); no pie charts
#
# Aktiv Grotesk is an Adobe font: it must be activated on the machine that
# renders the deck. Pass base_family = "sans" to use the system font.

theme_twill <- function(base_family = "Aktiv Grotesk", dark = FALSE, ...) {
  base <- if (requireNamespace("hrbrthemes", quietly = TRUE)) {
    hrbrthemes::theme_ipsum(base_family = base_family, ...)
  } else {
    warning("hrbrthemes is not installed; using theme_minimal() instead.")
    theme_minimal(base_family = base_family, ...)
  }

  background <- brand_role(if (dark) "dark" else "background")
  text <- brand_role(if (dark) "light" else "foreground")
  # Grid lines: the text color mixed most of the way into the background.
  grid <- grDevices::colorRampPalette(c(background, text))(10)[if (dark) 3 else 2]

  base +
    theme(
      plot.background = element_rect(fill = background, colour = NA),
      panel.background = element_rect(fill = background, colour = NA),
      legend.background = element_rect(fill = background, colour = NA),
      legend.key = element_rect(fill = background, colour = NA),
      text = element_text(colour = text),
      axis.text = element_text(colour = text),
      panel.grid.major = element_line(colour = grid),
      panel.grid.minor = element_blank(),
      plot.title.position = "plot",
      plot.title = element_text(size = 14, margin = margin(b = 8, unit = "pt")),
      plot.subtitle = element_text(size = 10),
      # A little room on the right so the last axis label is not clipped.
      plot.margin = margin(4, 12, 4, 0, unit = "pt")
    )
}

theme_set(theme_twill())


# -----------------------------------------------------------------------------
# Tables
# -----------------------------------------------------------------------------
# The house table: hairline rules between rows, a heavier rule under the last
# row, bold column headers, and the first column left-aligned with the rest
# right-aligned (override with `align`, e.g. "llrr"). The monospace face and
# font size come from twill.scss in the Twill extension (section 12).
#
#   twill_table(df, width = 0.8, notes = "Base: all respondents (n = 250).")
#
#   width     share of the slide width, 0 to 1
#   caption   a title above the table (optional)
#   notes     a note below the table (optional)
#   align     one letter per column: l, c, or r
#   dark      TRUE for a table on a statement, dark, or title slide
twill_table <- function(df, width = 1, caption = NULL, notes = NULL,
                        align = NULL, dark = FALSE) {
  n <- nrow(df)
  align <- align %||% stringr::str_c("l", strrep("r", ncol(df) - 1))

  strong <- brand_role(if (dark) "light" else "foreground")
  background <- brand_role(if (dark) "dark" else "background")
  hairline <- grDevices::colorRampPalette(c(background, strong))(10)[3]

  df |>
    tt(width = width, caption = caption, notes = notes) |>
    style_tt(i = 1:n, line = "b", line_width = 0.05, line_color = hairline) |>
    style_tt(i = n, line = "b", line_width = 0.15, line_color = strong) |>
    style_tt(i = 0, line = "b", line_width = 0.05, line_color = strong) |>
    style_tt(i = 0, bold = TRUE) |>
    style_tt(i = 0:n, align = align)
}
