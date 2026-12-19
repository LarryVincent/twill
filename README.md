# Twill

A Quarto revealjs format for research findings decks. Twill is the house slide format of Conclusive: one idea per slide, white pages set in a serif, a short red tick above every title, and large statement slides between sections. It is the sibling of [Tweed](https://github.com/LarryVincent/tweed), which does the same job for long-form HTML reports.

> **Status: version 0.2.0, in development.** Twill was generalized from a client findings deck. Version 0.2.0 starts a redesign: new type, a new title slide, and a footer. The components (quotes, tiles, tables, captions) follow in the next release. Component names may still change before 1.0.0.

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

This installs only the format, in `_extensions/twill/`. Then set `format: twill-revealjs` in the front matter. For the colors, fonts, and R helpers, also copy `_brand.yml` and `twill.R` from this repo into the project.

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

- The setup chunk loads the helpers with `source("twill.R")`. A path in a Quarto chunk is relative to the `.qmd`. Do not wrap it in `here()`, which points at the project root.
- `twill.R` looks for `_brand.yml` in the deck folder first, then in each folder above it. To share one brand file across several decks, keep a single `_brand.yml` at the project root and delete the copies in the deck folders.
- The front matter names the brand file (`brand: _brand.yml`). Without that line, a deck inside a Quarto project (one with a `_quarto.yml` at its root) would look for `_brand.yml` at the project root and render with no brand colors or fonts if it isn't there.

## What's in the box

| File | What it does | Edit it? |
|---|---|---|
| `_extensions/twill/_extension.yml` | Defines `twill-revealjs`: theme layers, title-slide partial, filter, the 1280 x 720 slide size, page numbers, hidden code | No. Override options in your front matter |
| `_extensions/twill/twill.scss` | The house theme: typography, slide types, footer, quotes, layouts, tables. Every size is a variable at the top of the file, and every section is commented | Only to change the house style |
| `_extensions/twill/title-slide.html` | The title slide and the footer: title, subtitle, the client, date, and context columns, the logo or wordmark, the web address | No |
| `_extensions/twill/twill.lua` | Loads fonts and icons from private kits, gives statement and dark slides their background, keeps headings inside components from becoming slides, and tidies the footer web address | No |
| `_brand.yml` | Color palette, color roles, and fonts, shared by the slides and the R plots | Yes, per project or per client |
| `twill.R` | `brand_color()`, `twill_pal()`, the `scale_*_twill()` scales, `theme_twill()`, `twill_table()`; sets the default ggplot theme | Rarely |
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

Do not repeat the path to `twill.scss` in a deck. The extension's folder differs by install method (see the note under "What's in the box"), and a path that does not exist stops the render.

The rule for where a style belongs: if every deck should have it, it goes in `twill.scss`. If it names something from one study, it goes in `deck.scss`. Colors go in neither file as hex codes; they come from `_brand.yml`.

## Colors

`_brand.yml` has two parts. The **palette** names every color the project may use. The **roles** say which palette color does which job:

| Role | Job | House color |
|---|---|---|
| `background` | Light slides, plot backgrounds | white |
| `foreground` | Text on light slides | ink |
| `dark` | Statement and dark slides | charcoal |
| `light` | Text and rules on dark slides | warm-white |
| `primary` | The tick above titles, links, emphasis, accent slides | red |

`twill.scss` draws only with these roles and mixes its grays from `foreground` and `background`. To re-skin a deck for a client, replace the palette and point the roles at the new names. If you rename palette colors, update `twill_palettes` in `twill.R` to match.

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
| `client`, `date`, `context` | Title slide, as up to three columns under the title. Each is a small caps label over an italic line. Leave one out and its column is not drawn |
| `summary` | Title slide, as a sentence or two between the title and the columns. Optional |
| `title-logo` | A logo image. Large at the bottom left of the title slide, small at the left of the footer |
| `wordmark` | A name in small capitals, in the same two places. Used only when there is no `title-logo` |
| `url` | The deck's web address, at the right of the footer beside the page number. It is a link |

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
| Statement | `## One large sentence {.statement}`. `.statement-sm` and `.statement-xs` step the size down; `-xs` leaves room for a paragraph |
| Divider | `# Part Two {.divider}` |
| Dark slide | `## Title {.dark}` |
| Accent slide | `## Title {.accent}`, or `## {.accent}` for a closing slide with no title |

Statement, dark, and accent slides take their background from `_brand.yml`, so no slide needs a hex code. A slide that sets its own `background-color` or `background-image` keeps it.

Every slide title carries a short tick above it in the brand's `primary` color. On an accent slide it turns light so it still shows. On a background image where the color does not show up, add `.rule-light` or `.rule-dark`. `.no-rule` removes it.

A title can run to two lines. Put `<br>` where the line breaks. Titles stay roman: Twill keeps italic for captions, source notes and the closing slide, because an italic phrase finishing a serif headline has become a common look of AI-made decks.

The slide is 1280 x 720. Text starts 160 from the left edge and everything is set flush left. These measurements, and every type size, are variables at the top of `twill.scss`; a deck can change one in the `scss:defaults` section of its `deck.scss`.

## Components

| Component | What it is | Markup |
|---|---|---|
| Keyline | A short paragraph that states the finding above a chart. Two sentences at most | `::: {.keyline}`; `.keyline-full` spans the slide |
| Mousetype | Small gray notes: base sizes, question wording, sources | `::: {.mousetype}`; also `.mousetype-sm`, `.mousetype-lg` |
| Bordered plot | A chart set off by a hairline rule above it | `::: {.bordered-plot}` |
| Data table | A tinytable, flush left, with numbers at one fixed width so columns line up | `twill_table(df)` in R |
| Pull quote | A large respondent quote with attribution | `::: {.pull-quote}` with `[Name]{.quote-name}` and `[Role]{.quote-role}` |
| Split quote | Two opposing quotes divided by a rule | `::: {.split-quote}` around Quarto `.columns`, with `[text]{.quote-text}` |
| Quote columns | Several short serif quotes side by side | `::: {.quote-columns}` around a bulleted list |
| Quote list | Short serif quotes stacked, each with a pilcrow | `::: {.quote-list}` around a bulleted list |
| Tiles | Two to six equal columns | `:::: {.tiles-3}` with `::: {.tile}` children; add `.ruled` or `.centered`. Tiles in a row are always equal height |
| Stat | A large figure with a short label | `[41%]{.stat-value}` and `[label]{.stat-label}` |
| Box | A rounded, outlined panel | `::: {.box}`; add `.white` for a white fill |
| Margin reference | A citation in the right margin of the slide | `::: {.margin-ref}` |
| Icon bullets | A list with an icon for each bullet | `<ul class="fa-ul">`; needs a Font Awesome kit |
| Text sizes | Enlarge a block of text | `::: {.text-lg}`, `::: {.text-xl}` |
| Widths | Hold text to a readable measure | `::: {.w-50}`, `::: {.w-66}`, `::: {.w-75}` |
| Emphasis | Inline accent color, italic | `[text]{.emphasize}` |
| Caps label | Small, bold, widely spaced capitals | `[Base]{.label}` |
| Reversed logo | Turns a one-color logo white on a dark or accent slide | `![](images/logo.svg){.logo-reverse}` |

Sizes share one suffix scale, as in Bootstrap: `-xs`, `-sm`, no suffix, `-lg`, `-xl`. A suffixed class is used on its own: `{.statement-sm}`, not `{.statement .statement-sm}`.

## Fonts

Two faces, both free and loaded from Google Fonts by `_brand.yml`. Twill needs no font accounts.

| Face | Used for |
|---|---|
| Newsreader | Nearly everything: slide titles, keylines, body text, quotes, tables |
| Hanken Grotesk | The small caps labels and the page number |

There is no monospace font. Inline code and code blocks use the reader's own system monospace.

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

Plots are separate. R draws plot text with a font installed on the machine that renders the deck, so activate Aktiv Grotesk in Adobe Creative Cloud first. Without it, call `theme_set(theme_twill(base_family = "sans"))`.

## Plots and tables in R

`source("twill.R")` in the setup chunk gives you:

| Function | What it does |
|---|---|
| `brand_color("plum")` | One or more palette colors by name. Stops on an unknown name |
| `twill_pal("likert", 5)` | A palette as hex codes: `categorical`, `sequential`, `diverging`, `likert` |
| `scale_fill_twill()`, `scale_color_twill()` | Discrete scales from any palette |
| `scale_fill_twill_c()`, `scale_color_twill_c()` | Continuous scales |
| `twill_highlight(x, "Brand")` | Fill values that highlight one category in red |
| `theme_twill()` | The plot theme, with the background matched to the slide. `dark = TRUE` for dark slides |
| `twill_table(df)` | The house table. `dark = TRUE` for dark slides |

## Requirements

- Quarto 1.6 or later.
- For R decks: ggplot2, tinytable, yaml, and stringr. The starter deck also loads tidyverse and scales. hrbrthemes is recommended; without it, plots fall back to `theme_minimal()`.
- Optional: an Adobe Fonts web project and a Font Awesome kit.

## The system

Twill is one module of a small publishing system. Each module does one job and installs on its own.

| Module | Job | Form |
|---|---|---|
| Brand | Colors, fonts | `_brand.yml` |
| [Tweed](https://github.com/LarryVincent/tweed) | Long-form HTML reports | Quarto format extension |
| Twill | Slide decks | Quarto format extension |
| R helpers | Plot theme, palettes, tables | `twill.R` here and `R/tweed.R` in Tweed, for now |

## Roadmap

- **R package.** `twill.R` and Tweed's `R/tweed.R` overlap. They will merge into one R package, so the plot and table specifications install once and update everywhere.
- **Plot templates.** The recurring survey charts (Likert bars, stacked bars, ranked bars) will ship in that package.
- **Access gate.** Password-protected decks will be a separate Quarto extension. Twill decks need no authentication.

## License

MIT. You may use, change, and share Twill, including in commercial work, as long as the copyright notice and license text in `LICENSE` stay with any copy or substantial portion of it. See [LICENSE](LICENSE).
