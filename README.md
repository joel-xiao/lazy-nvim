# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

Git Clone
```ssh
git clone https://github.com/joel-xiao/lazy-nvim.git $env:LOCALAPPDATA\nvim
```


## 版本要求

配置与插件跟随上游最新提交（含 blink.cmp v2），需要 Neovim ≥ 0.12。
blink.cmp 通过 Rust 源码构建，需要可用的 Cargo 工具链。
更新插件后运行 `:TSUpdate`，让语法解析器与高亮规则保持一致。
