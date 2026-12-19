--[[ ===========================================================================
  Twill: format filter
  ----------------------------------------------------------------------------
  This filter does the jobs the stylesheet cannot do on its own.

  1. FONTS AND ICONS FROM PRIVATE KITS
     _brand.yml can load Google fonts but not Adobe Fonts, and a Font Awesome
     kit is tied to one account. Both are set per deck (or per project, in
     _quarto.yml) so the IDs never live in the Twill repo:

         twill:
           adobe-fonts: abc1234     # Adobe Fonts web project ID
           serif: garamond-premier-pro   # font-family name from that project
           sans: aktiv-grotesk           # optional; caps labels only
           font-awesome: 0123456789      # Font Awesome kit ID

     `adobe-fonts` adds the project's stylesheet to the page. `sans` and
     `serif` set the CSS variables --twill-sans and --twill-serif, which
     twill.scss prefers over its own two faces. With no `twill:` block
     the deck uses the _brand.yml fonts and loads nothing extra.

     The render log warns when the block cannot do what it asks:
       - `adobe-fonts` or `font-awesome` is named but empty. This is what an
         unset environment variable looks like when the ID is read with
         "`r Sys.getenv('MY_KIT')`".
       - `sans` or `serif` is set but no Adobe Fonts project was loaded, so
         the face will show only where it is installed on the computer.

  2. SLIDE BACKGROUNDS WITHOUT HEX CODES
     revealjs sets a slide's background from an attribute on the slide, not
     from CSS, so a class alone cannot color a slide. This filter fills in
     the attribute from _brand.yml:

         ## A dark slide {.dark}          ->  background: brand `dark`
         ## An accent slide {.accent}     ->  background: brand `primary`
         ## Fin. {.fin}                   ->  background: palette `lavender`

     Statement slides are white. Add .dark to make one dark:
     `## A big sentence {.statement .dark}`.

     A slide that sets its own background (color, image, video, or iframe)
     is left alone. The title slide is white; a deck makes it dark by
     setting `title-slide-attributes` itself.

  3. HEADINGS INSIDE COMPONENTS
     A heading that opens a block, such as

         ::: {.tile}
         ### First
         Text.
         :::

     makes Pandoc turn the whole block into a <section>. revealjs reads every
     <section> as a slide, so a row of three tiles would become three hidden
     sub-slides. This filter puts an empty HTML comment ahead of such a
     heading, which keeps the block an ordinary <div>. Quarto's own blocks
     that use an opening heading as a title (callouts, tabsets) are skipped.

  4. THE FOOTER WEB ADDRESS
     `url:` in the front matter (or in _quarto.yml, for a whole project) is
     printed in the footer by title-slide.html. This filter tidies it: the
     footer shows the address without "https://" and links to it with.

  5. A DATE WRITTEN AS TEXT
     Quarto reads `date:` as a calendar date and reformats it, so
     `date: "Spring 2027"` would print as 2027-01-01. When the deck's own
     front matter gives a date with a letter in it ("Spring 2027",
     "Week 7", "December 2026"), this filter passes the words through as
     written. A date in figures (2026-12-19) and the keywords `today`, `now`
     and `last-modified` are still formatted by Quarto with `date-format`.
=========================================================================== ]]

-- Colors used only if _brand.yml is missing or does not define the name.
local FALLBACK = { dark = "#251E2B", primary = "#C0292D", lavender = "#D7D2D9" }

-- Slide classes that imply a background, and the brand color each one uses:
-- a role (dark, primary) or a palette name (lavender).
local BACKGROUND_ROLE = {
  ["dark"]   = "dark",
  ["accent"] = "primary",
  ["fin"]    = "lavender",
}

-- Look up a color role or palette name in _brand.yml.
--
-- Quarto's brand API changed between releases:
--   1.6        get_color(name)
--   1.7+       get_color(mode, name), where mode is "light" or "dark";
--              these versions also have has_mode()
-- so check which form is present before calling. Older releases keep the
-- module under _quarto.modules instead of quarto.brand. If no form answers,
-- use the house color so the deck still renders.
local function brand_color(role)
  local api = quarto.brand
  if api == nil and _quarto and _quarto.modules then
    api = _quarto.modules.brand
  end
  if type(api) == "table" and api.get_color then
    local ok, color
    if api.has_mode then
      ok, color = pcall(api.get_color, "light", role)
    else
      ok, color = pcall(api.get_color, role)
    end
    -- A name the brand file does not define can come back as the name
    -- itself; only a real color value is accepted.
    if ok and type(color) == "string" and color:match("^#%x+$") then return color end
  end
  return FALLBACK[role]
end

-- Read one key from the `twill:` block as plain text, or nil if absent.
local function option(meta, key)
  local block = meta.twill
  if type(block) ~= "table" or block[key] == nil then return nil end
  local value = pandoc.utils.stringify(block[key])
  if value == "" then return nil end
  return value
end

-- True when the deck names the key but its value is empty.
local function is_blank(meta, key)
  local block = meta.twill
  return type(block) == "table"
    and block[key] ~= nil
    and pandoc.utils.stringify(block[key]) == ""
end

-- Kit IDs and font names go straight into the page <head>, so accept only
-- the characters they can legitimately contain.
local function is_kit_id(value)
  return value:match("^[%w]+$") ~= nil
end

local function is_font_name(value)
  return value:match("^[%w%s%-]+$") ~= nil
end

-- True if the slide already says what its background should be.
local function has_background(el)
  for name, _ in pairs(el.attributes) do
    if name:match("^background") or name:match("^data%-background") then
      return true
    end
  end
  return false
end

-- The `date:` line of the deck's own front matter, exactly as typed, or nil.
-- Quarto has already reformatted meta.date by the time a filter runs, so the
-- only place the original words survive is the source file.
local function date_as_written()
  local path = quarto.doc and quarto.doc.input_file
  if not path then return nil end
  local file = io.open(path, "r")
  if not file then return nil end
  local first = file:read("l")
  if not first or not first:match("^%-%-%-%s*$") then
    file:close()
    return nil
  end
  local found = nil
  for line in file:lines() do
    if line:match("^%-%-%-%s*$") or line:match("^%.%.%.%s*$") then break end
    local value = line:match("^date:%s*(.-)%s*$")
    if value then
      found = value
      break
    end
  end
  file:close()
  if not found then return nil end

  -- Take off the quotes, or an unquoted value's trailing comment.
  local quoted = found:match('^"(.*)"') or found:match("^'(.*)'")
  local text = quoted or found:gsub("%s+#.*$", "")
  local keywords = { ["today"] = true, ["now"] = true, ["last-modified"] = true }
  -- Words only: no letters means a date in figures, and code (`r ...`,
  -- {{< ... >}}) is left for Quarto to run.
  if text == "" or keywords[text:lower()] then return nil end
  if not text:match("%a") or text:match("[`{]") then return nil end
  -- An ISO date with a time (2026-12-19T09:00) has a letter but is figures.
  if text:match("^%d%d%d%d%-%d%d%-%d%d") then return nil end
  return text
end

local function head_and_title(meta)
  local head = {}
  local vars = {}

  local adobe = option(meta, "adobe-fonts")
  local adobe_loaded = false
  if adobe then
    if is_kit_id(adobe) then
      table.insert(head,
        '<link rel="stylesheet" href="https://use.typekit.net/' .. adobe .. '.css">')
      adobe_loaded = true
    else
      quarto.log.warning("twill: adobe-fonts must be a web project ID such as abc1234; ignored.")
    end
  elseif is_blank(meta, "adobe-fonts") then
    quarto.log.warning(
      "twill: adobe-fonts is empty, so no Adobe Fonts project was loaded. "
      .. "If it reads an environment variable, check that the variable is set.")
  end

  for _, role in ipairs({ "sans", "serif" }) do
    local family = option(meta, role)
    if family then
      if is_font_name(family) then
        table.insert(vars, "--twill-" .. role .. ': "' .. family .. '";')
        if not adobe_loaded then
          quarto.log.warning(
            "twill: " .. role .. ' is set to "' .. family .. '" but no Adobe Fonts '
            .. "project was loaded. The slides will show that font only where it is "
            .. "installed, and the system font everywhere else.")
        end
      else
        quarto.log.warning("twill: " .. role .. " must be a font-family name; ignored.")
      end
    end
  end
  if #vars > 0 then
    table.insert(head, "<style>:root{" .. table.concat(vars) .. "}</style>")
  end

  local kit = option(meta, "font-awesome")
  if kit then
    if is_kit_id(kit) then
      table.insert(head,
        '<script src="https://kit.fontawesome.com/' .. kit .. '.js" crossorigin="anonymous"></script>')
    else
      quarto.log.warning("twill: font-awesome must be a kit ID; ignored.")
    end
  elseif is_blank(meta, "font-awesome") then
    quarto.log.warning(
      "twill: font-awesome is empty, so no icon kit was loaded and icon bullets "
      .. "will show no icons. If it reads an environment variable, check that the "
      .. "variable is set.")
  end

  if #head > 0 then
    quarto.doc.include_text("in-header", table.concat(head, "\n"))
  end

  -- Footer web address. title-slide.html prints `url` in the footer. Here it
  -- is split into the text to show (no "https://", no trailing slash) and
  -- the address to link to, so either way of writing it works:
  --     url: example.com/deck      url: https://example.com/deck
  if meta.url ~= nil then
    local url = pandoc.utils.stringify(meta.url)
    local text = url:gsub("^%a[%w+.-]*://", ""):gsub("/+$", "")
    if text ~= "" then
      local href = url:match("^%a[%w+.-]*://") and url or ("https://" .. text)
      meta["twill-url-text"] = pandoc.MetaString(text)
      meta["twill-url-href"] = pandoc.MetaString(href)
    end
  end

  -- A date written as text prints as written (see 5 above).
  if meta.date ~= nil then
    local ok, text = pcall(date_as_written)
    if ok and text then
      meta.date = pandoc.MetaInlines(pandoc.Inlines(pandoc.Str(text)))
    end
  end

  return meta
end

local function slide_background(el)
  if has_background(el) then return nil end
  for _, class in ipairs(el.classes) do
    local role = BACKGROUND_ROLE[class]
    if role then
      el.attributes["background-color"] = brand_color(role)
      return el
    end
  end
  return nil
end

-- Blocks whose opening heading Quarto itself consumes as a title.
local function uses_heading_as_title(el)
  for _, class in ipairs(el.classes) do
    if class == "panel-tabset" or class:match("^callout") then return true end
  end
  return false
end

local function keep_block_a_div(el)
  local first = el.content[1]
  if first == nil or first.t ~= "Header" or first.level < 3 then return nil end
  if uses_heading_as_title(el) then return nil end
  table.insert(el.content, 1, pandoc.RawBlock("html", "<!-- -->"))
  return el
end

return {
  { Meta = head_and_title },
  { Header = slide_background, Div = keep_block_a_div },
}
