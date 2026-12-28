local api = vim.api

local M = {}

local namespaces = setmetatable({}, {
  __index = function(t, key)
    local value = api.nvim_create_namespace("greenlight_lsp_codelens:" .. key)
    rawset(t, key, value)
    return value
  end,
})

if not GREENLIGHT_OLD_DISPLAY then
  GREENLIGHT_OLD_DISPLAY = vim.lsp.codelens.display
end

M.display = function(lenses, bufnr, client_id)
  bufnr = bufnr or vim.api.nvim_get_current_buf()

  if vim.bo[bufnr].filetype ~= "go" then
    return GREENLIGHT_OLD_DISPLAY(lenses, bufnr, client_id)
  end

  if not lenses or not next(lenses) then
    return
  end

  local lenses_by_lnum = {}
  for _, lens in pairs(lenses) do
    local line_lenses = lenses_by_lnum[lens.range.start.line]
    if not line_lenses then
      line_lenses = {}
      lenses_by_lnum[lens.range.start.line] = line_lenses
    end
    table.insert(line_lenses, lens)
  end

  local ns = namespaces[client_id]
  api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)

  local num_lines = api.nvim_buf_line_count(bufnr)
  for i, line_lenses in pairs(lenses_by_lnum) do
    local num_line_lenses = #line_lenses
    if i >= 0 and i <= num_lines and num_line_lenses > 0 then
      local chunks = { { "> ", "NonText" } }
      local n = 1
      for j = 1, num_line_lenses do
        local lens = line_lenses[j]
        local text = lens.command and lens.command.title or "Unresolved lens ..."
        n = n + 1
        chunks[n] = { text, "NonText" }
        if j < num_line_lenses then
          n = n + 1
          chunks[n] = { " | ", "LspCodeLensSeparator" }
        end
      end
      api.nvim_buf_set_extmark(bufnr, ns, i, 0, {
        hl_mode = "combine",
        virt_text = {},
        virt_lines = { chunks },
        virt_lines_above = true,
      })
    end
  end
end

M.telescope = function() end

return M
