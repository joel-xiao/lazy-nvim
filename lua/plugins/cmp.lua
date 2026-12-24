-- 补全既要跟手，也要把「推荐项」留住：
-- 自动导入、Vue 模板组件/属性、行内预览。上次为了去噪把 template 里的 vtsls 整段丢掉了。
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
  -- 只丢掉 Emmet/HTML 的 Text；vtsls 的 Text 里常有自动导入候选
  if item.kind == Kind.Text and item.client_name ~= "vtsls" then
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
  -- script：vue_ls 的标签会污染 TS 推荐；template 必须留着 vtsls（组件/props/插值）
  if in_script then
    return client ~= "vue_ls"
  end
  if in_style then
    return client ~= "vtsls"
  end
  return true
end

return {
  {
    "saghen/blink.cmp",
    opts = function(_, opts)
      opts.fuzzy = vim.tbl_deep_extend("force", opts.fuzzy or {}, {
        implementation = "prefer_rust",
        max_typos = function(keyword)
          return #keyword < 4 and 0 or 1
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
          max_items = 80,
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
        -- 当前选中项以灰字跟在光标后，相当于编辑器的「推荐预览」
        ghost_text = {
          enabled = true,
          show_with_selection = true,
          show_without_selection = true,
          show_with_menu = true,
          show_without_menu = true,
        },
      })

      opts.completion.menu.draw = opts.completion.menu.draw or {}
      opts.completion.menu.draw.treesitter = {}

      opts.sources = opts.sources or {}
      opts.sources.min_keyword_length = 1
      opts.sources.providers = vim.tbl_deep_extend("force", opts.sources.providers or {}, {
        lsp = {
          async = true,
          timeout_ms = 200,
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
          score_offset = -4,
          min_keyword_length = 2,
          max_items = 8,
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
