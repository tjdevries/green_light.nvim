local codelens = require 'gl.codelens'
local eq = assert.are.same

local function make_go_buf(n_lines)
  local buf = vim.api.nvim_create_buf(false, true)
  local lines = {}
  for i = 1, n_lines do
    lines[i] = 'func f' .. i .. '() {}'
  end
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].filetype = 'go'
  return buf
end

describe('gl.codelens.display', function()
  it('places extmarks only on lines with lenses and preserves separators', function()
    local buf = make_go_buf(50)
    local lenses = {
      { range = { start = { line = 0 } }, command = { title = 'run test' } },
      { range = { start = { line = 0 } }, command = { title = 'debug test' } },
      { range = { start = { line = 25 } } },
      { range = { start = { line = 999 } }, command = { title = 'out of range' } },
      { range = { start = { line = -1 } }, command = { title = 'negative line' } },
    }

    codelens.display(lenses, buf, 7)

    local ns = vim.api.nvim_get_namespaces()['greenlight_lsp_codelens:7']
    assert.is_not_nil(ns)
    local marks = vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true })
    eq(2, #marks)

    eq(0, marks[1][2])
    eq({
      {
        { '> ', 'NonText' },
        { 'run test', 'NonText' },
        { ' | ', 'LspCodeLensSeparator' },
        { 'debug test', 'NonText' },
      },
    }, marks[1][4].virt_lines)

    eq(25, marks[2][2])
    eq({
      {
        { '> ', 'NonText' },
        { 'Unresolved lens ...', 'NonText' },
      },
    }, marks[2][4].virt_lines)
  end)
end)
