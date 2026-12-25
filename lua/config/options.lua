-- 动态取当前 python3，避免 venv 随 Homebrew Python 升级断链
vim.g.python3_host_prog = vim.fn.exepath("python3")

-- Mason 安装的 LSP / formatter / linter 加入 PATH，避免 nvim 内找不到工具
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if not vim.env.PATH:find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- This file is automatically loaded by plugins.core
-- vim.g.mapleader = " "
-- vim.g.maplocalleader = "\\"

-- LazyVim auto format
vim.g.autoformat = false
vim.b.autoformat = false

vim.opt.guifont = {
  "JetBrainsMonoNL Nerd Font Propo:h14",
  "JetBrainsMono Nerd Font:h14",
  "JetBrains Mono:h14"
}

-- if the completion engine supports the AI source,
-- use that instead of inline suggestions
-- vim.g.ai_cmp = false

-- set to `true` to follow the main branch
-- you need to have a working rust toolchain to build the plugin
-- in this case.
vim.g.lazyvim_blink_main = false

-- 修复浮窗 / 图片偏移问题(禁用 noice.nvim 内置的 “WezTerm 偏移补偿” 逻辑)
vim.g.noice_no_wezterm_hack = true

-- 降低 CursorHold 触发频率（默认 4000，此前误设 400 反而提高 10 倍），减少编辑时的重复计算
vim.opt.updatetime = 2000
vim.opt.timeoutlen = 300

-- 关闭平滑滚动：终端里逐行插值重绘会看起来发飘/闪，方向键与翻页直接到位更跟手
vim.opt.smoothscroll = false

-- 关闭 snacks 的全部动画（indent scope 动画会以 120fps 局部重绘，方向键连按时
-- 高亮行会和滚动后的屏幕错位、闪烁，并且每次移动都重置定时器导致卡顿）
vim.g.snacks_animate = false

-- 终端缓冲区（:terminal）光标不闪；整体重写避免叠加出重复的 t: 项
vim.o.guicursor = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20,t:block-blinkon0-TermCursor"

-- 大文件保护：超过阈值的缓冲区关闭 Treesitter，保留代码补全并使用正则高亮
require("config.bigfile").setup()
