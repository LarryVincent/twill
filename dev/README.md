# dev

Test decks for work on the Twill format. They are not part of the template: `quarto use template` does not copy this folder.

`e-concepts.qmd` rebuilds the fifteen direction-E concept boards, one slide each, with made-up data. Render it after a change to the theme and compare each slide with its board.

```bash
quarto render dev/e-concepts.qmd
```

`_extensions` is a link to the format in the repo root, so the deck always uses the working copy.

The closing slide shows a drawing, `images/gwen-fine-nose.png`. The file is not in the repo (see `.gitignore` here). Copy it into `dev/images/` to see it; without it the browser shows its missing-image mark at the right of that slide.
