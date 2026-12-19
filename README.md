# Twill

A Quarto revealjs format for research findings decks. Twill is the house slide format of Conclusive: one idea per slide, white pages set in a serif, a short red tick above every title, and large statement slides between sections. It is the sibling of [Tweed](https://github.com/LarryVincent/tweed), which does the same job for long-form HTML reports.

> **Status: version 0.3.0, in development.** Twill was generalized from a client findings deck. Version 0.2.0 started a redesign: new type, a new title slide, and a footer. Version 0.3.0 finishes it: captions, fields, quotes, big numbers, tiles, tables, the closing slide, and charts through the maison package. Component names may still change before 1.0.0.

## Start a new deck

```bash
mkdir my-deck && cd my-deck
quarto use template LarryVincent/twill
```

This copies the format and a starter deck into the folder. The starter `.qmd` takes the folder's name and doubles as a style guide: each slide demonstrates one component. Keep the slides you need and delete the rest. Then render:

```bash
quarto render my-deck.qmd
```

## Add Twill to an existing project

```bash
quarto add LarryVincent/twill
```

This installs only the format, in `_extensions/twill/`. Then set `format: twill-revealjs` in the front matter. For the colors, fonts, and R setup, also copy `_brand.yml` and `twill.R` from this repo into the project.

## Update

```bash
quarto update extension LarryVincent/twill
```

## Where a deck lives in a project

A deck is a self-contained folder. It usually sits inside a larger research project:

```
project-root/
├── R/
├── data/
├── export/
└── reports/
    └── my-deck/            <- run `quarto use template` here
        ├── my-deck.qmd
        ├── _brand.yml
        ├── deck.scss
        ├── twill.R
        ├── images/
        └── _extensions/twill/
```

Everything the deck needs is found relative to the deck folder, not the project root:

- The setup chunk loads the R setup with `source("twill.R")`. A path in a Quarto chunk is relative to the `.qmd`. Do not wrap it in `here()`, which points at the project root.
- `twill.R` looks for `_brand.yml` in the deck folder first, then in each folder above it. To share one brand file across several decks, keep a single `_brand.yml` at the project root and delete the copies in the deck folders.
- The front matter names the brand file (`brand: _brand.yml`). Without that line, a deck inside a Quarto project (one with a `_quarto.yml` at its root) would look for `_brand.yml` at the project root and render with no brand colors or fonts if it isn't there.

## What's in the box

| File | What it does | Edit it? |
|---|---|---|
| `_extensions/twill/_extension.yml` | Defines `twill-revealjs`: theme layers, title-slide partial, filter, the 1280 x 720 slide size, page numbers, hidden code, and the deck defaults listed under "Defaults the format sets" | No. Override options in your front matter |
| `_extensions/twill/twill.scss` | The house theme: typography, slide types, footer, quotes, layouts, tables. Every size is a variable at the top of the file, and every section is commented | Only to change the house style |
| `_extensions/twill/title-slide.html` | The title slide and the footer: title, subtitle, the columns under the title, the logo or wordmark, the web address | No |
| `_extensions/twill/twill.lua` | Loads fonts and icons from private kits, gives dark, accent and closing slides their background, keeps headings inside components from becoming slides, tidies the footer web address, and prints a date written in words as written | No |
| `_brand.yml` | Color palette, color roles, and fonts for the slides | Yes, per project or per client |
| `twill.R` | Sets up the maison package for slides: chart theme, face, size, device, and table alignment. Adds `twill_px()`, `twill_canvas()`, `twill_caps()`, `twill_words()`, `twill_table()`, `brand_color()` | Rarely |
| `deck.scss` | Styles for this deck only | Yes |
| `images/logo-placeholder.svg` | Stand-in logo for the title slide, the footer, and the closing slide | Replace it |

Installed from GitHub, the extension folder is `_extensions/LarryVincent/twill/`. In a clone of this repo it is `_extensions/twill/`. Nothing in a deck depends on which.

## How the styling is layered

Four layers, each building on the one before it:

1. **default** is Quarto's base revealjs theme.
2. **brand** brings in the colors and fonts from `_brand.yml`.
3. **twill.scss** adds the house design.
4. **deck.scss** adds rules for this deck only.

`twill-revealjs` applies the first three on its own. A deck adds the fourth by naming only its own file, and Quarto appends it to the list:

```yaml
format:
  twill-revealjs:
    theme: [deck.scss]
```

### Defaults the format sets

`_extension.yml` sets these, so a deck's front matter does not need them. Any of them can be overridden under `format: twill-revealjs:`.

| Option | Value | Why |
|---|---|---|
| `auto-stretch` | `false` | revealjs would otherwise stretch a chart to fill the slide and move its caption underneath |
| `fig-cap-location`, `tbl-cap-location` | `top` | Captions sit above the figure or table |
| `crossref: title-delim` | a non-breaking space and an em dash | "Figure 6 — caption" |
| `menu`, `progress` | `false` | The footer is the only furniture on a slide |

Do not repeat the path to `twill.scss` in a deck. The extension's folder differs by install method (see the note under "What's in the box"), and a path that does not exist stops the render.

The rule for where a style belongs: if every deck should have it, it goes in `twill.scss`. If it names something from one study, it goes in `deck.scss`. Colors go in neither file as hex codes; they come from `_brand.yml`.

## Colors

`_brand.yml` has two parts. The **palette** names every color the project may use. The **roles** say which palette color does which job:

| Role | Job | House color |
|---|---|---|
| `background` | Light slides, plot backgrounds | white |
| `foreground` | Text on light slides | ink |
| `dark` | Dark slides | charcoal |
| `light` | Text and rules on dark slides | warm-white |
| `primary` | The tick above titles, links, emphasis, accent slides | red |

`twill.scss` draws only with these roles and mixes its grays from `foreground` and `background`. To re-skin a deck for a client, replace the palette and point the roles at the new names. One palette name is used directly: `lavender`, the background of the closing slide. Charts take their colors from the maison package, not from this file.

## Title slide and footer

The title slide and the footer are filled in from the front matter. Only `title` is required.

```yaml
title: "Deck Title"
subtitle: "What the study found"
client: "Client Name"
date: today
context: "Work session"
title-logo: images/logo.svg
url: example.com/deck
```

| Field | Where it shows |
|---|---|
| `title` | Title slide, in roman |
| `subtitle` | Title slide, in italic on the line under the title |
| `client`, `date`, `context` | Title slide, as up to three columns under the title, labeled CLIENT, DATE and CONTEXT. Each is a small caps label over an italic line. Leave one out and its column is not drawn |
| `title-columns` | The same row of columns with your own labels, in place of the three above. See below |
| `summary` | Title slide, as a sentence or two between the title and the columns. Optional |
| `title-logo` | A logo image. Large at the bottom left of the title slide, small at the left of the footer |
| `wordmark` | A name in small capitals, in the same two places. Used only when there is no `title-logo` |
| `url` | The deck's web address, at the right of the footer beside the page number. It is a link |

**Your own column labels.** A deck that is not for a client, such as a lecture, can label the columns itself. `title-columns` is a list of `label` and `value` pairs. When it is set, `client`, `date` and `context` are not printed.

```yaml
title-columns:
  - label: Course
    value: "GSBA 509"
  - label: Date
    value: "Spring 2027"
  - label: Case
    value: "The renewal problem"
```

(The key is not plain `columns` because Quarto keeps that name for another option and rejects a list there.)

**Dates.** A date written in words prints as written: `date: "Spring 2027"`, `date: "Week 7"`, `date: "December 2026"`. Quarto would otherwise read these as calendar dates and reformat them. `date: today` and a date in figures (`2026-12-19`) are formatted by Quarto with `date-format`, as usual. This works for a `date:` line in the deck's own front matter. A value in `title-columns` is never reformatted.

The footer is on every slide except the title slide: a pale hairline, the logo or wordmark on the left, the web address and the page number on the right. With no logo, wordmark, or `url`, it is the hairline and the page number.

**Logo or wordmark.** A client deck usually has a logo. A deck with no logo, such as a lecture, can use a wordmark instead:

```yaml
wordmark: "Your Name"
```

If both are set, the logo is used. A one-color logo works best: on dark and accent slides the footer turns the logo white.

**The web address.** Write `url` without `https://`, and keep it short and lowercase, since people type it from a photo of the slide. If a deck does not set `url`, Quarto looks for one in the project's `_quarto.yml`. So a set of decks that live on one site can share the site's address and each deck can still print its own:

```yaml
# _quarto.yml, once for the whole project
url: example.com/course

# one deck's front matter, when it has a page of its own
url: example.com/course/week-7
```

With no `url` in either place, the footer prints no address.

**A dark title slide.** The title slide is white. To make it dark, give it a background color and the text and logo turn light:

```yaml
title-slide-attributes:
  data-background-color: "#251E2B"
```

`author` is not shown on the title slide. A deck with no `title` has no title slide and no footer.

## Slide types

| Slide | Markup |
|---|---|
| Title slide | Front matter. See "Title slide and footer" above |
| Standard slide | `## The finding, stated as a sentence` |
| Two-line title | `## The claim,<br>then its catch` |
| Statement | `## One large sentence {.statement}`. White. `.statement-sm` and `.statement-xs` step the size down; `-xs` leaves room for a paragraph. Add `.dark` for a dark one |
| Divider | `# Part Two {.divider}`. A `.fields` block under the heading lists what the part covers |
| Quote | `##` with no title, then a `.pull-quote` |
| Numbers | A `.fields` block in which each field has a `.stat-value` |
| Dark slide | `## Title {.dark}` |
| Accent slide | `## Title {.accent}` |
| Closing slide | `## End. {.fin}` |

Two modifiers go on any slide:

| Class | What it does |
|---|---|
| `.wide` | Content runs to the footer's right edge instead of stopping at the text edge. With the default symmetrical footer (160 from each edge) the two are the same, so `.wide` only matters if a deck sets `$twill-footer-edge-right` smaller |
| `.dense` | Body text, keylines and tables step down one size, for a slide that carries a lot of text |

Statement slides are white. Dark, accent and closing slides take their background from `_brand.yml`, so no slide needs a hex code. A slide that sets its own `background-color` or `background-image` keeps it.

Every slide title carries a short tick above it in the brand's `primary` color. On an accent slide it turns light so it still shows. On a background image where the color does not show up, add `.rule-light` or `.rule-dark`. `.no-rule` removes it.

A title can run to two lines. Put `<br>` where the line breaks. Titles stay roman: Twill keeps italic for captions, quotes, source notes and the closing slide, because an italic phrase finishing a serif headline has become a common look of AI-made decks.

The slide is 1280 x 720. Text starts 160 from the left edge and everything is set flush left. These measurements, and every type size, are variables at the top of `twill.scss`; a deck can change one in the `scss:defaults` section of its `deck.scss`. Type sizes are multiples of one base size, `$twill-font-size` (20px). Slides scale to the window as a whole; nothing reflows on a small screen.

**The closing slide.** The title is a large italic word at the bottom left of a pale lavender slide. This is the one slide whose title is italic. Client decks close on one plain word:

```markdown
## End. {.fin}
```

A teaching deck can add a small italic line, which sits at the top, and an image, which sits at the right:

```markdown
## Fin. {.fin}

To be continued, next week.

![](images/drawing.png)
```

The background is the `lavender` color in `_brand.yml`'s palette (`#D7D2D9` if the palette has none). The footer stays, with its hairline in black.

## Components

| Component | What it is | Markup |
|---|---|---|
| Keyline | A short paragraph that states the finding above a chart. Two sentences at most | `::: {.keyline}`; `.keyline-full` spans the slide |
| Caption | "Figure 6 — *caption*" above a figure or table, numbered through the deck | Give the chunk a `fig-` or `tbl-` label and write `fig-cap: "*The caption*"` |
| Source note | The base or source, in italic under a figure or table | `::: {.source}` |
| Fields | A row of columns, each a caps label over an italic line. Up to three are wide; four or more are narrow | `:::: {.fields}` with `::: {.field}` children, each `[Label]{.label}`, a blank line, then the text. `.ruled` on the container adds a hairline above |
| Big number | A field with a large figure between the label and the line | `[38]{.stat-value}` in a field; add `.emphasize` to make one number red |
| Pull quote | A large italic quote with a caps role and italic lines under it. Type the quotation marks yourself | `::: {.pull-quote}` with `[Role]{.quote-name}` and `[Detail]{.quote-role}` |
| Split quote | Two opposing quotes, each under a caps label | `::: {.split-quote}` around Quarto `.columns`, each with a `###` label and `[text]{.quote-text}`. Put `.wide` on the slide |
| Quote columns | Several short serif quotes side by side | `::: {.quote-columns}` around a bulleted list |
| Quote list | Short serif quotes stacked, each with a pilcrow | `::: {.quote-list}` around a bulleted list |
| Tiles | Two to six equal columns, each a caps label over text. Two tiles carry a phrase; four or more carry a sentence | `:::: {.tiles-3}` with `::: {.tile}` children. `.ruled` draws one thin rule above the row; `.centered` centers each tile. `.muted` on a tile strikes its text through, for "not this / this" |
| Mousetype | Small italic notes: question wording, method, the note under a tile's sentence | `::: {.mousetype}`; also `.mousetype-sm`, `.mousetype-lg` |
| Tip | An instruction to whoever edits the deck, in indigo sans with a speech bubble. The starter template uses one per slide; delete them before a deck goes out | `::: {.tip}` |
| Data table | A table the reader compares down the columns, set entirely in IBM Plex Mono | Any `tt()` or Markdown table |
| Table of words | A table the reader reads across, set in Newsreader with caps headers | `twill_words()` in R, or a `::: {.words}` div around the table. `stub = TRUE` or `.stub` sets the first column as caps labels |
| Stat | A large figure with a short label, in a tile | `[41%]{.stat-value}` and `[label]{.stat-label}` |
| Bordered plot | A chart set off by a hairline rule above it | `::: {.bordered-plot}` |
| Box | A rounded, outlined panel | `::: {.box}`; add `.white` for a white fill |
| Margin reference | A citation in the right margin of the slide | `::: {.margin-ref}` |
| Icon bullets | A list with an icon for each bullet | `<ul class="fa-ul">`; needs a Font Awesome kit |
| Text sizes | Enlarge a block of text | `::: {.text-lg}`, `::: {.text-xl}` |
| Widths | Hold text to a readable measure | `::: {.w-50}`, `::: {.w-66}`, `::: {.w-75}` |
| Emphasis | Inline accent color, italic | `[text]{.emphasize}` |
| Caps label | Small, bold, widely spaced capitals | `[Base]{.label}` |
| Reversed logo | Turns a one-color logo white on a dark or accent slide | `![](images/logo.svg){.logo-reverse}` |

Sizes share one suffix scale, as in Bootstrap: `-xs`, `-sm`, no suffix, `-lg`, `-xl`. A suffixed class is used on its own: `{.statement-sm}`, not `{.statement .statement-sm}`.

### Which face for a table

Set a table by what the reader does with it, and never mix faces inside one table.

- **IBM Plex Mono**, every cell, header and note, when the reader compares numbers down columns: roughly half or more of the cells are figures. This is the default.
- **Newsreader** when the reader reads across rows: voice attributes, plans, definitions.
- A slide table with only one or two figures per row is a point, not data. Use a table of words, or a numbers slide.

The caption above the table is Newsreader either way.

## Fonts

Three faces, all free and loaded from Google Fonts by `_brand.yml`. Twill needs no font accounts.

| Face | Used for |
|---|---|
| Newsreader | Nearly everything: slide titles, keylines, body text, quotes, captions, tables of words, chart text |
| Hanken Grotesk | The small caps labels and the page number |
| IBM Plex Mono | Data tables and code |

To use an Adobe Fonts face in place of either one, add a `twill:` block to the deck's front matter:

```yaml
twill:
  adobe-fonts: abc1234          # your Adobe Fonts web project ID
  serif: garamond-premier-pro   # the font-family name from that project
  font-awesome: 0123456789      # your Font Awesome kit ID, for icon bullets
```

`sans:` works the same way and changes the caps labels. To set these once for every deck in a project, put the block in `_quarto.yml`.

If the block names a kit but the ID is empty, or sets `sans` or `serif` without loading an Adobe Fonts project, the render log prints a warning that starts with `twill:`. The deck still renders.

**Keep these IDs out of public repositories.** They belong to your accounts. That is why they are set per project and are not part of Twill.

Charts are separate. R draws chart text with a font installed on the machine that renders the deck, so install Newsreader and Hanken Grotesk there (both are free from Google Fonts). `maison::check_maison_fonts()` reports what is missing.

## Charts and tables in R

Charts and tables are styled by the [maison](https://github.com/LarryVincent/maison) package. `twill.R` holds no theme or palette of its own. `source("twill.R")` in the setup chunk sets maison up for slides, once, so a deck needs no `knitr:` block in its front matter and no theme call in its chunks:

- **Charts** use `theme_maison()` in Newsreader on a transparent background, drawn with the ragg device at 200 dpi. Hanken Grotesk is used only for caps legends and panel labels.
- **Size.** One inch of figure is 96 px of slide. A figure 10 in wide (the default) fills the 960 px text column. Set `fig-height` per chunk.
- **Tables.** Every `tt()` gets the house alignment: first column left, the rest right. The faces, sizes and rules come from `twill.scss`.

| Function | What it does |
|---|---|
| `twill_theme(...)` | `theme_maison()` with the slide defaults, for a chart that varies them: `twill_theme(grid = FALSE)`, `twill_theme(dark = TRUE)` |
| `twill_type` | The chart type scale in slide pixels: `body`, `chart`, `value`, `note`, `caps` |
| `twill_px(px)` | A size in slide pixels, for the `size` of `geom_text()` or a `linewidth` |
| `twill_canvas(width, height)` | Scales and an empty theme for drawing a chart in slide pixels |
| `twill_caps(x)` | Text as a letter-spaced caps label, for a legend or panel label |
| `twill_words(x, stub = FALSE)` | Marks a tinytable as a table of words |
| `twill_table(df)` | `tt()` with width, caption, notes and alignment in one call |
| `brand_color("plum")` | One or more `_brand.yml` palette colors by name. Stops on an unknown name |

Colors and scales come from maison: `maison_colors`, `scale_fill_maison_d()`, `scale_fill_maison_likert()`, and the rest.

To change a default for one deck, set an option before sourcing the file:

```r
options(twill.font_size = 22)     # if deck.scss changes $twill-font-size
options(twill.base_family = "Hanken Grotesk")
source("twill.R")
```

**Drawing a chart in slide pixels.** A chart that has to line up with the type around it (a ledger of rows, bars under caps labels) is easiest to draw in the slide's own pixels. Give the chunk the size in inches (px / 96), show it at that many pixels, and finish the plot with `twill_canvas()`:

```r
#| fig-width: 9.375      # 900 / 96
#| fig-height: 2.625     # 252 / 96
#| out-width: "900px"

ggplot(df) +
  geom_text(aes(x = 0, y = y, label = name), hjust = 0,
            size = twill_px(twill_type$body)) +
  twill_canvas(900, 252)
```

`dev/e-concepts.qmd` has three worked examples.

## Requirements

- Quarto 1.6 or later.
- For R decks: ggplot2, tinytable, maison, ragg, and yaml. The starter deck also loads tidyverse.
- Newsreader and Hanken Grotesk installed on the machine that renders the deck, for chart text.
- Optional: an Adobe Fonts web project and a Font Awesome kit.

## The system

Twill is one module of a small publishing system. Each module does one job and installs on its own.

| Module | Job | Form |
|---|---|---|
| Brand | Colors, fonts | `_brand.yml` |
| [Tweed](https://github.com/LarryVincent/tweed) | Long-form HTML reports | Quarto format extension |
| Twill | Slide decks | Quarto format extension |
| maison | Chart theme, palettes, table theme | R package |
| R setup | Applies maison to slides | `twill.R` |

## Roadmap

- **Projector format.** A sibling format for a large room: bigger type and heavier rules, made by resetting size variables alone.
- **Plot templates.** The recurring survey charts (Likert bars, stacked bars, ranked bars, ledgers) will ship in maison.
- **Access gate.** Password-protected decks will be a separate Quarto extension. Twill decks need no authentication.

## License

MIT. You may use, change, and share Twill, including in commercial work, as long as the copyright notice and license text in `LICENSE` stay with any copy or substantial portion of it. See [LICENSE](LICENSE).
