-- 大文件保护
-- Treesitter 每次输入都要重解析整棵语法树（Vue 还会带上 ts/scss/css 注入），
-- 实测 3000 行左右的 .vue 单次按键延迟 80ms+，是编辑大文件卡顿的主因。
-- 超过阈值的缓冲区改用 Vim 自带的正则语法高亮，延迟可降到原来的 1/3 左右。
local M = {}

M.max_lines = 1200 -- 超过这个行数就启用保护
M.max_bytes = 128 * 1024 -- 或文件大于 128 KB

-- 这些类型用 Vim 自带的 HtmlIndent() 缩进，比清空 indentexpr 更符合预期
local html_like = { vue = true, html = true, svelte = true, htmldjango = true }

local function too_big(buf)
  if vim.api.nvim_buf_line_count(buf) > M.max_lines then
    return true
  end
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" then
    return false
  end
  local size = vim.fn.getfsize(path)
  return size > M.max_bytes
end

function M.apply(buf)
  local ft = vim.bo[buf].filetype
  -- snacks.bigfile 对超大文件会把 filetype 设成 bigfile，这时没有可用的正则语法
  local syntax_ft = ft ~= "bigfile" and ft or ""

  -- 每次进窗口都检查：`:e` 重载后 FileType 会重新启动 treesitter，需要再停一次
  if vim.treesitter.highlighter.active[buf] then
    pcall(vim.treesitter.stop, buf)
  end
  if syntax_ft ~= "" and vim.bo[buf].syntax ~= syntax_ft then
    vim.bo[buf].syntax = syntax_ft
  end

  if not vim.b[buf].big_buffer then
    vim.b[buf].big_buffer = true
    vim.notify(
      string.format("大文件模式（%d 行）：已关闭 Treesitter 与自动补全，改用正则语法高亮", vim.api.nvim_buf_line_count(buf)),
      vim.log.levels.INFO,
      { title = "大文件", id = "bigfile.mode" }
    )
  end

  -- 窗口相关选项每次进窗口都设置一次
  vim.bo[buf].indentexpr = html_like[ft] and "HtmlIndent()" or ""
  vim.wo.foldmethod = "manual"
  vim.wo.foldexpr = ""
  vim.wo.conceallevel = 0
  vim.b[buf].completion = false -- blink.cmp 会读取这个开关
  vim.b[buf].miniindentscope_disable = true
  vim.b[buf].snacks_indent = false
end

function M.setup()
  vim.api.nvim_create_autocmd("BufWinEnter", {
    group = vim.api.nvim_create_augroup("config_bigfile", { clear = true }),
    callback = function(ev)
      if vim.bo[ev.buf].buftype ~= "" then
        return
      end
      if vim.b[ev.buf].big_buffer or too_big(ev.buf) then
        M.apply(ev.buf)
      end
    end,
  })
end

return M
