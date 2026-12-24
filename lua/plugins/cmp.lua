-- 补全既要跟手，也要准：
-- 1. LSP 异步弹出（Vue 上 vue_ls + vtsls 齐活才出菜单会拖 200ms~2s）
-- 2. 关掉 typo 匹配、精确项置顶，避免 con 打出 onMounted
-- 3. snippet/buffer 降权；. 触发时不出 snippet
-- 4. .vue 按注入语言过滤：script 只用 vtsls，template/style 只用 vue_ls
local Kind

local function vue_lang_at_cursor()
  if vim.bo.filetype ~= "vue" then
    return nil
  end
  local ok, parser = pcall(vim.treesitter.get_parser, 0)
  if not ok or not parser then
    return nil
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  row = row - 1
  local range = { row, col, row, col }
  pcall(function()
    parser:parse(range)
  end)
  local success, ltree = pcall(function()
    return parser:language_for_range(range)
  end)
  if success and ltree then
    return ltree:lang()
  end
end

local function keep_lsp_item(item, region)
  Kind = Kind or require("blink.cmp.types").CompletionItemKind
  -- Emmet / 单词级 Text 最容易把列表打乱
  if item.kind == Kind.Text then
    return false
  end
  if not region then
    return true
  end
  local client = item.client_name
  local in_script = region == "typescript"
    or region == "javascript"
    or region == "tsx"
    or region == "jsx"
    or region == "typescriptreact"
    or region == "javascriptreact"
  local in_style = region == "css" or region == "scss" or region == "less" or region == "postcss"
  if in_script then
    return client ~= "vue_ls"
  end
  if in_style then
    return client ~= "vtsls"
  end
  -- template / 顶层 vue：丢掉 TS 符号，只留 vue_ls 的标签/指令
  return client ~= "vtsls"
end

return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts.fuzzy = vim.tbl_deep_extend("force", opts.fuzzy or {}, {
        implementation = "prefer_rust",
        -- 短词不容错，长词最多 1 个 typo
        max_typos = function(keyword)
          return #keyword < 5 and 0 or 1
        end,
        use_proximity = true,
        sorts = { "exact", "score", "sort_text" },
      })

      opts.completion = vim.tbl_deep_extend("force", opts.completion or {}, {
        keyword = { range = "prefix" },
        trigger = {
          show_on_keyword = true,
          show_on_trigger_character = true,
        },
        list = {
          max_items = 40,
        },
        menu = {
          auto_show = true,
          auto_show_delay_ms = 0,
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 80,
          treesitter_highlighting = false,
        },
      })

      -- LazyVim 默认给 LSP 项做 treesitter 高亮；空表 deep_extend 清不掉 list
      opts.completion.menu.draw = opts.completion.menu.draw or {}
      opts.completion.menu.draw.treesitter = {}

      opts.sources = opts.sources or {}
      opts.sources.min_keyword_length = 1
      opts.sources.providers = vim.tbl_deep_extend("force", opts.sources.providers or {}, {
        lsp = {
          async = true,
          timeout_ms = 80,
          score_offset = 20,
          transform_items = function(_, items)
            local region = vue_lang_at_cursor()
            local seen, out = {}, {}
            for _, item in ipairs(items) do
              if keep_lsp_item(item, region) then
                local key = (item.label or "")
                  .. "\0"
                  .. tostring(item.kind)
                  .. "\0"
                  .. tostring(item.client_name or "")
                if not seen[key] then
                  seen[key] = true
                  out[#out + 1] = item
                end
              end
            end
            return out
          end,
        },
        snippets = {
          score_offset = -6,
          min_keyword_length = 2,
          max_items = 4,
          should_show_items = function(ctx)
            return ctx.trigger.initial_kind ~= "trigger_character"
          end,
        },
        buffer = {
          score_offset = -10,
          min_keyword_length = 3,
          max_items = 4,
        },
        path = {
          min_keyword_length = 0,
        },
      })

      return opts
    end,
  },
  {
    "L3MON4D3/LuaSnip",
    optional = true,
    opts = {
      delete_check_events = "InsertLeave",
    },
  },
}
