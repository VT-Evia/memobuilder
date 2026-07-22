-- Pandoc Lua filter: prepends a MEMORANDUM header block (To/From/Date/Re)
-- built from document metadata. Used for the DOCX build; the PDF build
-- gets the equivalent header from templates/memo.latex instead.

local function meta_str(meta, key)
  if meta[key] == nil then
    return ""
  end
  return pandoc.utils.stringify(meta[key])
end

function Pandoc(doc)
  local meta = doc.meta

  local to = meta_str(meta, "to")
  local from = meta_str(meta, "from")
  local date = meta_str(meta, "date")
  local subject = meta_str(meta, "subject")

  local title = pandoc.Div(
    { pandoc.Para({ pandoc.Str("MEMORANDUM") }) },
    pandoc.Attr("", {}, { ["custom-style"] = "Title" })
  )

  local function label_cell(text)
    return { pandoc.Plain({ pandoc.Strong({ pandoc.Str(text) }) }) }
  end
  local function value_cell(text)
    return { pandoc.Plain({ pandoc.Str(text) }) }
  end

  local simple_table = pandoc.SimpleTable(
    {},
    { pandoc.AlignLeft, pandoc.AlignLeft },
    { 0.15, 0.85 },
    {},
    {
      { label_cell("To:"), value_cell(to) },
      { label_cell("From:"), value_cell(from) },
      { label_cell("Date:"), value_cell(date) },
      { label_cell("Re:"), value_cell(subject) },
    }
  )
  local header_table = pandoc.utils.from_simple_table(simple_table)

  local rule = pandoc.HorizontalRule()

  local new_blocks = { title, header_table, rule }
  for _, b in ipairs(doc.blocks) do
    table.insert(new_blocks, b)
  end

  -- Prevent pandoc's writers from also auto-rendering a title block
  -- (e.g. a stray "date" paragraph in docx) from this metadata; we've
  -- already used the values above to build our own header.
  local new_meta = doc.meta
  new_meta.title = nil
  new_meta.author = nil
  new_meta.date = nil

  return pandoc.Pandoc(new_blocks, new_meta)
end
