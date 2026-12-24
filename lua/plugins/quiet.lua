-- 抑制工具缺失、废弃 server 等无意义提示，避免打断编辑
local noise = {
  "does not have a configuration",
  "requires a preprocessor",
  "Tool not found",
  "Linter not found",
  "Formatter not found",
  "No specs found for module",
}

local function is_noise(msg)
  if type(msg) ~= "string" then
    return false
  end
  for _, pattern in ipairs(noise) do
    if msg:find(pattern, 1, true) then
      return true
    end
  end
  return false
end

return {
  {
    "LazyVim/LazyVim",
    init = function()
      local handler = vim.lsp.handlers["window/showMessage"]
      vim.lsp.handlers["window/showMessage"] = function(err, result, ctx, config)
        if is_noise(result and result.message) then
          return
        end
        return handler(err, result, ctx, config)
      end
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = {
      -- 自动格式化已关闭，格式化工具缺失时不再弹窗
      default_format_opts = { quiet = true },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      -- 打开文件时不立即跑 linter，减少切换缓冲区的卡顿
      events = { "BufWritePost", "InsertLeave" },
    },
  },
  {
    "saghen/blink.cmp",
    opts = {
      -- 已有本地编译的 Rust fuzzy 库，显式指定避免回退 Lua 时弹 warning
      fuzzy = { implementation = "prefer_rust" },
    },
  },
}
