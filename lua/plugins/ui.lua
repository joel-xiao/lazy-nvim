return {
  -- 精简通知与视觉元件，避免未安装工具反复弹错、打断编辑
  {
    "snacks.nvim",
    opts = function(_, opts)
      -- 图片预览依赖 ImageMagick（magick），已安装，可正常在 Ghostty 中渲染
      opts.image = opts.image or {}
      opts.image.enabled = true

      -- statuscolumn 由 LazyVim 在 options.lua 统一配置，不重复启用
      opts.statuscolumn = opts.statuscolumn or {}
      opts.statuscolumn.enabled = false

      -- 关闭 snacks 的滚动动画：每帧重绘在终端里看着闪且拖沓，直接跳转更跟手
      opts.scroll = opts.scroll or {}
      opts.scroll.enabled = false

      -- 关闭 indent 缩进作用域的动画（保留静态缩进线和 scope 高亮）
      -- 连按方向键时它会在每次移动后重绘一段行区域，终端里会出现高亮行错位/闪烁
      opts.indent = opts.indent or {}
      opts.indent.animate = opts.indent.animate or {}
      opts.indent.animate.enabled = false

      -- 停止移动光标时的作用域扫描与 LSP 引用高亮请求。
      opts.scope = { enabled = false }
      opts.words = { enabled = false }

      -- 通知只保留 WARN 及以上，屏蔽 info/debug 噪音
      opts.notifier = opts.notifier or {}
      opts.notifier.level = vim.log.levels.WARN
      opts.notifier.filter = function(notif)
        local msg = type(notif.msg) == "string" and notif.msg or table.concat(notif.msg or {}, " ")
        for _, pattern in ipairs({
          "does not have a configuration",
          "requires a preprocessor",
          "Tool not found",
          "Linter not found",
          "Formatter not found",
          "No specs found for module",
        }) do
          if msg:find(pattern, 1, true) then
            return false
          end
        end
        return true
      end
      return opts
    end,
  },
  {
    "folke/noice.nvim",
    opts = {
      routes = {
        -- LSP 进度、搜索统计等刷屏消息降级为底部迷你提示
        {
          filter = { event = "msg_show", any = { { find = "LSP" }, { find = "%d+L, %d+B" } } },
          view = "mini",
        },
      },
    },
  },
}
