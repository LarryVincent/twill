# =============================================================================
# Twill: R setup for a deck: chart defaults, tables, and drawing helpers
# -----------------------------------------------------------------------------
# Source this file in a deck's setup chunk:
#
#   source("twill.R")
#
# Inside a Quarto chunk, paths are relative to the .qmd, so this finds the
# copy that sits beside the deck. That holds wherever the deck folder lives
# in a larger project (for example root/reports/my-deck/). Do not wrap the
# path in here(): here() points at the project root.
#
# Charts and tables are styled by the maison package. This file holds no
# theme and no palette of its own. It sets maison up once for slides, so a
# deck needs no `knitr:` block in its front matter and no theme call in its
# chunks:
#
#   charts   theme_maison() in Newsreader on a transparent background, drawn
#            with the ragg device at 200 dpi. One inch of figure is 96 px of
#            slide, so a 10 in figure fills the 960 px text column.
#   tables   every tinytable gets the house alignment (first column left, the
#            rest right). The faces, sizes and rules come from twill.scss.
#
# What it gives you:
#   twill_px()         a size in slide pixels, for geom_text(size = )
#   twill_canvas()     scales for drawing a chart in slide pixels
#   twill_words()      marks a tinytable as a table of words (Newsreader)
#   twill_table()      tt() with a width, caption, notes and alignment
#   brand_color()      one or more _brand.yml palette colors by name
#   brand_role()       a _brand.yml color role as a hex code
#
# Requires: ggplot2, tinytable, maison, yaml
#
# To change a default for one deck, set an option BEFORE sourcing this file:
#   options(twill.font_size = 22)                   # match $twill-font-size
#   options(twill.base_family = "Hanken Grotesk")   # chart text face
#   options(twill.base_size = 16)                   # axis text size, in pt
#   options(twill.dpi = 300)
# =============================================================================

library(ggplot2)
library(tinytable)
library(maison)

# `%||%` is built into R 4.4+; define it for older versions.
if (!exists("%||%", baseenv())) `%||%` <- function(x, y) if (is.null(x)) y else x


# -----------------------------------------------------------------------------
# Chart defaults
# -----------------------------------------------------------------------------
# Charts are set in the serif, like the slide around them. The sans-serif
# (Hanken Grotesk) is used only for caps legends and facet labels, the same
# job it has on the slides.
#
# Sizes: a figure is shown at 96 slide pixels to the inch, so 1 pt of chart
# text is 1.333 px on the slide. Chart text follows the deck's base size, the
# same number as $twill-font-size in twill.scss. If a deck changes one, it
# should change the other:
#
#   options(twill.font_size = 22)    # before source("twill.R")

twill_font_size <- getOption("twill.font_size", 20)

# The type scale for charts, in slide pixels. These are the same multiples of
# the base size that twill.scss uses for the matching text on the slide.
twill_type <- list(
  body  = twill_font_size,             # row labels and figures in a ledger
  chart = twill_font_size * 0.8636,    # axis and category labels
  value = twill_font_size * 0.7727,    # figures printed on a bar
  note  = twill_font_size * 0.6818,    # small italic labels under a bar
  caps  = twill_font_size * 0.5455     # caps legends and panel labels
)

twill_serif <- getOption("twill.base_family", "Newsreader")
twill_sans <- "Hanken Grotesk"
# In points: the `chart` size above.
twill_base_size <- getOption("twill.base_size", twill_type$chart * 0.75)

# theme_maison() with the slide defaults. Pass any theme_maison() argument to
# vary one chart: twill_theme(grid = FALSE), twill_theme(dark = TRUE).
twill_theme <- function(base_family = twill_serif, base_size = twill_base_size,
                        background = "transparent", ...) {
  theme_maison(
    base_family = base_family,
    base_size = base_size,
    background = background,
    ...
  )
}

theme_set(twill_theme())

# Text drawn by geom_text() and geom_label() takes the same face.
update_geom_defaults("text", list(family = twill_serif))
update_geom_defaults("label", list(family = twill_serif))

# The device and resolution, set once for every chunk that follows. A deck
# sets only the size of each figure (fig-width, fig-height, in inches).
if (isTRUE(getOption("knitr.in.progress"))) {
  knitr::opts_chunk$set(
    dev = "ragg_png",
    dpi = getOption("twill.dpi", 200),
    dev.args = list(bg = "transparent")
  )
}


# -----------------------------------------------------------------------------
# Drawing in slide pixels
# -----------------------------------------------------------------------------
# A chart that has to line up with the slide (a ledger, a row of bars under
# caps labels) is easiest to draw in the slide's own pixels: x runs left to
# right, y runs top to bottom, and every size is the px value from the
# design. Give the chunk the same size in inches (px / 96) and show it at
# that many pixels:
#
#   #| fig-width: 9.375      # 900 / 96
#   #| fig-height: 2.625     # 252 / 96
#   #| out-width: "900px"
#
#   ggplot(df) +
#     geom_text(aes(x = 0, y = y, label = name), hjust = 0,
#               size = twill_px(twill_type$body)) +
#     twill_canvas(900, 252)

# A text size in slide pixels, for the `size` of geom_text() and annotate().
twill_px <- function(px) px * 0.75 / .pt

# Scales and an empty theme for a chart `width` x `height` slide pixels.
twill_canvas <- function(width, height) {
  list(
    scale_x_continuous(limits = c(0, width), expand = expansion(0)),
    scale_y_reverse(limits = c(height, 0), expand = expansion(0)),
    coord_cartesian(clip = "off"),
    theme_void(),
    theme(plot.margin = margin(0, 0, 0, 0))
  )
}

# A caps label, as on the slides: Hanken Grotesk bold, 12 px, widely spaced.
# ggplot cannot track letters, so thin spaces are put between them instead.
# Use it for legends and panel labels:
#
#   geom_text(aes(x, y, label = twill_caps(name)), family = twill_sans,
#             fontface = "bold", size = twill_px(twill_type$caps))
twill_caps <- function(x) {
  toupper(x) |>
    strsplit("") |>
    vapply(\(chars) paste(chars, collapse = "\u200a"), character(1))
}


# -----------------------------------------------------------------------------
# Colors
# -----------------------------------------------------------------------------
# brand_color() reads the deck's _brand.yml, so a chart can name a color the
# same way the slides do. The maison palette (maison_colors) holds the house
# colors; brand_color() is for a deck whose _brand.yml differs from it.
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
#   3. The folder this file is in (the deck folder). This covers sourcing it
#      from the console, where the working directory is the project root.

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
    beside <- file.path(dirname(this_file), "_brand.yml")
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
# resolves both.
brand_role <- function(role) {
  value <- twill_brand$color[[role]]
  if (is.null(value)) stop("_brand.yml has no color role: ", role)
  if (value %in% names(twill_colors)) unname(twill_colors[value]) else value
}


# -----------------------------------------------------------------------------
# Tables
# -----------------------------------------------------------------------------
# Set a table by what the reader does with it, and never mix faces in one
# table.
#
#   Data tables     The reader compares numbers down the columns. Set entirely
#                   in IBM Plex Mono. This is the default: any tt() is one.
#   Tables of words The reader reads across the rows (voice attributes, plans,
#                   definitions). Set in Newsreader. Pipe the table through
#                   twill_words(), or wrap the chunk in a `::: {.words}` div.
#
# The faces, sizes and rules are drawn by twill.scss (section 12), not here,
# so a table follows the deck's type scale. This file only sets the
# alignment: first column left, the rest right for a data table; every
# column left for a table of words.

# The theme tinytable applies to every tt() in the deck.
twill_tt_theme <- function(x, ...) {
  k <- ncol(x)
  x <- style_tt(x, i = 0:nrow(x), j = 1, align = "l")
  if (k > 1) x <- style_tt(x, i = 0:nrow(x), j = 2:k, align = "r")
  x
}

options(tinytable_tt_theme = twill_tt_theme)

# Mark a table as a table of words: Newsreader, every column left-aligned.
#
#   tt(voice) |> twill_words()
#
#   stub   TRUE sets the first column as caps labels, for a table whose rows
#          are each named by one or two words.
twill_words <- function(x, stub = FALSE) {
  class <- if (stub) "tinytable words stub" else "tinytable words"
  x |>
    theme_html(class = class) |>
    style_tt(i = 0:nrow(x), j = seq_len(ncol(x)), align = "l")
}

# tt() with the usual arguments in one call.
#
#   twill_table(df, width = 0.8, notes = "Base: all respondents (n = 250).")
#
#   width     share of the slide's text column, 0 to 1, or one share per column
#   caption   a title above the table (optional). In a chunk with a `tbl-`
#             label, use the chunk's tbl-cap instead so the table is numbered
#   notes     a note below the table (optional)
#   align     one letter per column: l, c, or r
twill_table <- function(df, width = 1, caption = NULL, notes = NULL,
                        align = NULL) {
  table <- tt(df, width = width, caption = caption, notes = notes)
  if (!is.null(align)) table <- style_tt(table, i = 0:nrow(df), align = align)
  table
}
