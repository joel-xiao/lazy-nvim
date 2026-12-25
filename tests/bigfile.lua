-- nvim --clean --headless -l tests/bigfile.lua
vim.opt.rtp:prepend(vim.fn.getcwd())
local guard = require("config.bigfile")
guard.setup()
local function changed(lines)
  -- 编辑事件有 1 秒节流，等待上一缓冲区的检测窗口结束。
  vim.wait(1010)
  vim.cmd.enew()
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.api.nvim_exec_autocmds("TextChangedI", { buffer = 0 })
  vim.wait(10)
end
changed({ "small" })
assert(not vim.b.big_buffer and vim.b.completion == nil)
local lines = {}
for i = 1, 1300 do lines[i] = "// code" end
changed(lines)
assert(vim.b.big_buffer and vim.b.completion == nil, "large code must keep completion")
assert(vim.bo.indentexpr == "" and vim.bo.synmaxcol == 200)
vim.bo.indentexpr = "1"
vim.api.nvim_exec_autocmds("FileType", { buffer = 0 })
vim.wait(10)
assert(vim.bo.indentexpr == "" and vim.b.completion == nil)
changed({ string.rep("x", 2000) })
assert(vim.b.big_buffer and vim.b.completion == nil, "long lines keep completion")
vim.b.completion = false
guard.apply(0)
assert(vim.b.completion == false, "respect explicit completion opt-outs")
print("PASS: big-file rendering guards preserve completion and explicit opt-outs")
vim.cmd("qa!")
