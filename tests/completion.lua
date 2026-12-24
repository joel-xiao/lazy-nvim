-- Integration check with the installed vtsls/Vue servers and blink.cmp.
-- nvim --headless -i NONE '+lua vim.schedule(function() local ok,err=pcall(dofile,"tests/completion.lua"); if not ok then print(err); vim.cmd("cquit 1") end end)'
local dir = vim.fn.tempname()
vim.fn.mkdir(dir, "p")
vim.fn.writefile({ '{"compilerOptions":{"target":"ESNext","strict":true},"include":["*.ts","*.vue"]}' }, dir .. "/tsconfig.json")
local lines = {}
for i = 1, 1300 do lines[#lines + 1] = "// completion guard regression" end
lines[#lines + 1] = 'const completionProbe = { expectedProperty: 1 };'
lines[#lines + 1] = 'completionProbe.'
vim.fn.writefile(lines, dir .. "/probe.ts")
vim.cmd("cd " .. vim.fn.fnameescape(dir))
vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/probe.ts"))
require("lazy").load({ plugins = { "nvim-lspconfig", "blink.cmp" } })
vim.api.nvim_win_set_cursor(0, {#lines, #lines[#lines]})
vim.api.nvim_exec_autocmds("User", {pattern="LazyFile"})
local ready = vim.wait(15000, function()
  for _, client in ipairs(vim.lsp.get_clients({bufnr=0})) do
    if client.name == "vtsls" and client.initialized then return true end
  end
  return false
end, 50)
print("PROBE: big_buffer=" .. tostring(vim.b.big_buffer) .. " completion=" .. tostring(vim.b.completion) .. " blink_enabled=" .. tostring(require("blink.cmp.config").enabled()) .. " vtsls_ready=" .. tostring(ready))
if ready then
  local client = vim.lsp.get_clients({bufnr=0, name="vtsls"})[1]
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  params.position.character = #lines[#lines]
  local response, err = client:request_sync("textDocument/completion", params, 15000, 0)
  local result = response and response.result
  local items = result and (result.items or result) or {}
  local found = false
  for _, item in ipairs(items) do if item.label == "expectedProperty" then found = true end end
  assert(found, "TypeScript property completion missing")
  print("PROBE: LSP_items=" .. #items .. " expectedProperty=" .. tostring(found) .. " error=" .. vim.inspect(err))
end
assert(ready, "vtsls did not attach")
assert(require("blink.cmp.config").enabled(), "blink disabled for large TS")
local vue = { '<script setup lang="ts">', 'const vueProbe = { expectedVueProperty: 1 };', 'vueProbe.', '</script>', '<template><div /></template>' }
for i = 1, 1300 do vue[#vue + 1] = '<!-- completion guard regression -->' end
vim.fn.writefile(vue, dir .. "/probe.vue")
vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/probe.vue"))
local attached = vim.wait(15000, function()
  local clients = vim.lsp.get_clients({bufnr=0,name="vtsls"})
  return clients[1] and clients[1].initialized
end, 50)
assert(attached, "vtsls did not attach to Vue")
assert(require("blink.cmp.config").enabled(), "blink disabled for large Vue")
local client = vim.lsp.get_clients({bufnr=0,name="vtsls"})[1]
vim.api.nvim_win_set_cursor(0,{3,9})
local params = vim.lsp.util.make_position_params(0,client.offset_encoding)
params.position.character = 9
local response, err = client:request_sync("textDocument/completion",params,15000,0)
local result=response and response.result
local items=result and (result.items or result) or {}
local found=false
for _,item in ipairs(items) do if item.label=="expectedVueProperty" then found=true end end
print("PROBE: Vue blink_enabled=" .. tostring(require("blink.cmp.config").enabled()) .. " LSP_items=" .. #items .. " expectedVueProperty=" .. tostring(found) .. " error=" .. vim.inspect(err))
assert(found,"Vue property completion missing")
vim.fn.delete(dir, "rf")
vim.cmd("qa!")
