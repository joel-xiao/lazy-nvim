-- 在内存中判断大小，覆盖未保存缓冲区以及编辑过程中增长的文件。
local M = {}
M.max_lines = 1200
M.max_bytes = 128 * 1024

local function too_big(buf)
  local lines = vim.api.nvim_buf_line_count(buf)
  local bytes = vim.api.nvim_buf_get_offset(buf, lines)
  return lines > M.max_lines or bytes > M.max_bytes or bytes / math.max(lines, 1) > 1000
end

function M.apply(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  vim.b[buf].big_buffer = true
  vim.b[buf].miniindentscope_disable = true
  vim.b[buf].snacks_indent = false
  pcall(vim.treesitter.stop, buf)
  -- Vue 的 HtmlIndent() 同样可能扫描多行；大文件保留自动缩进，避免表达式缩进。
  vim.bo[buf].indentexpr = ""
  vim.bo[buf].synmaxcol = 200
  local ft = vim.bo[buf].filetype
  if ft ~= "" and ft ~= "bigfile" then
    vim.bo[buf].syntax = ft
  end
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.wo[win].foldmethod = "manual"
    vim.wo[win].foldexpr = ""
    vim.wo[win].conceallevel = 0
  end
end

function M.setup()
  local group = vim.api.nvim_create_augroup("config_bigfile", { clear = true })
  local last_check = 0
  vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType", "TextChanged", "TextChangedI" }, {
    group = group,
    callback = function(ev)
      if vim.bo[ev.buf].buftype ~= "" then
        return
      end
      if vim.b[ev.buf].big_buffer then
        if ev.event == "FileType" or ev.event == "BufWinEnter" then
          M.apply(ev.buf)
          vim.schedule(function() M.apply(ev.buf) end)
        end
        return
      end
      -- 保留“缓冲区编辑中增长”的检测，但每键触发改为 1s 节流，避免高频输入时反复测量
      if ev.event == "TextChanged" or ev.event == "TextChangedI" then
        local now = vim.uv.hrtime() / 1e6
        if now - last_check < 1000 then
          return
        end
        last_check = now
      end
      if too_big(ev.buf) then
        -- 保留 LSP/补全，只在其它 FileType handler 完成后停止昂贵的高亮/缩进。
        local first = not vim.b[ev.buf].big_buffer
        vim.b[ev.buf].big_buffer = true
        if first or ev.event == "FileType" or ev.event == "BufWinEnter" then
          M.apply(ev.buf)
          vim.schedule(function() M.apply(ev.buf) end)
        end
      end
    end,
  })
end

return M
