local gl_test = require 'gl.test'
local eq = assert.are.same

local function setup_run()
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(buf)
  local run = setmetatable({ cases = {}, ordered = {} }, gl_test.TestRun)
  gl_test.TestRun._current_run = run
  gl_test.TestRun._current_bufnr = buf
  run:handle_line(buf, { Action = 'run', Test = 'TestFirst', Package = 'example' })
  run:handle_line(buf, { Action = 'output', Test = 'TestFirst', Output = 'first fail line\n' })
  run:handle_line(buf, { Action = 'fail', Test = 'TestFirst', Package = 'example' })
  run:handle_line(buf, { Action = 'run', Test = 'TestSecond', Package = 'example' })
  run:handle_line(buf, { Action = 'output', Test = 'TestSecond', Output = 'second fail line\n' })
  run:handle_line(buf, { Action = 'fail', Test = 'TestSecond', Package = 'example' })
  return buf, run
end

describe('gl.test TestRun', function()
  it('finds test cases and toggles display without nil bufnr errors', function()
    local buf, run = setup_run()
    local second_line = run.cases.TestSecond:get_start_row(buf) + 1
    local found_second = run:find_test_case(second_line + 1)
    assert.is_not_nil(found_second)
    eq('TestSecond', found_second.name)

    vim.api.nvim_win_set_cursor(0, { second_line + 1, 0 })
    gl_test.toggle_display()
    eq(false, run.cases.TestSecond.displayed)
    eq(second_line, vim.api.nvim_win_get_cursor(0)[1])
  end)

  it('finds a test case whose header is on line 1 (row 0)', function()
    local buf, run = setup_run()
    -- Remove leading empty line so TestFirst header moves to 0-indexed row 0
    vim.api.nvim_buf_set_lines(buf, 0, 1, false, {})
    eq(0, run.cases.TestFirst:get_start_row(buf))

    local found_header = run:find_test_case(1)
    assert.is_not_nil(found_header)
    eq('TestFirst', found_header.name)

    local found_body = run:find_test_case(2)
    assert.is_not_nil(found_body)
    eq('TestFirst', found_body.name)
  end)
end)
