-- Pandoc filter for cross references in PDF.
--
-- For typst/pdf output, convert 'link' to 'ref', such that a page
-- number is also displayed beside the reference.
--
-- For html output, the page number is not relevant, so just keep
-- the link.

-- Inform luacheck about some globals, provided by 'pandoc'.
-- luacheck: globals pandoc Link FORMAT

function Link(el)
  if FORMAT:match("typst") then
    local id = el.target:match("^#(.+)$")
    -- not a local link, keep it as it is
    if not id then
      return nil
    end

    local text = pandoc.utils.stringify(el.content)

    return pandoc.RawInline(
        "typst",
        '#context { let target = query(<' .. id ..
        '>).first(); link(<' .. id ..
        '>)[' .. text .. ' (#ref(<' .. id ..
        '>, form: "page"))] }'
    )

  end

  -- Keep the ordinary clickable link in HTML and other formats.
  return nil
end

