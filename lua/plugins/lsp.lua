local ts_suggest = {
  -- 未导入符号、跨文件/依赖的推荐项（VS Code 里那批自动导入）
  autoImports = true,
  includeCompletionsForModuleExports = true,
  includeAutomaticOptionalChainCompletions = true,
  includeCompletionsWithSnippetText = true,
  completeFunctionCalls = true,
  names = false,
}

local ts_preferences = {
  includePackageJsonAutoImports = "on",
}

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- 关闭 inlay hints：减少视觉噪音和编辑时的重绘开销
      inlay_hints = { enabled = false },
      -- 诊断只保留 error / warn，输入时不刷新，行内文本不带来源信息
      diagnostics = {
        update_in_insert = false,
        severity = { min = vim.diagnostic.severity.WARN },
        virtual_text = { spacing = 2, source = false },
      },
      servers = {
        -- Mason 的 vetur-vls 映射到已废弃的 vuels，新版 nvim-lspconfig 无此配置，禁用以消除启动警告
        vuels = { enabled = false },
        -- Mason 会自动启用所有已装 server，未启用 extra 的语言需显式关闭
        ruby_lsp = { enabled = false },
        -- 项目使用 scss，Tailwind v4 对预处理器配置持续弹警告
        tailwindcss = { enabled = false },
        -- Markdown LSP 常报 "Workspace folder is bogus"，且对编辑帮助有限
        marksman = { enabled = false },
        vtsls = {
          settings = {
            complete_function_calls = true,
            typescript = {
              suggest = ts_suggest,
              preferences = ts_preferences,
            },
            javascript = {
              suggest = ts_suggest,
              preferences = ts_preferences,
            },
          },
        },
      },
    },
  },
}
