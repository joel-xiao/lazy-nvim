-- Ghostty/TypeSwitch 只能按 App 记输入法，看不到里面的 nvim。
-- 离开插入模式切到 ABC，进插入模式恢复上次输入法，避免 Normal 下插件命令打成中文。
return {
  {
    "keaising/im-select.nvim",
    event = "InsertEnter",
    config = function()
      require("im_select").setup({
        default_im_select = "com.apple.keylayout.ABC",
        default_command = "macism",
        set_default_events = { "VimEnter", "FocusGained", "InsertLeave", "CmdlineLeave" },
        set_previous_events = { "InsertEnter" },
        keep_quiet_on_no_binary = true,
        async_switch_im = true,
      })
    end,
  },
}
