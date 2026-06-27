-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.opt.mousescroll = "ver:1,hor:1"
vim.opt.guicursor = table.concat({
  "n-v-c:block-blinkon0",
  "i-ci-ve:ver25-blinkon0",
  "r-cr:hor20-blinkon0",
  "o:hor50-blinkon0",
}, ",")

vim.api.nvim_create_user_command("LspInfo", function()
  if Snacks and Snacks.picker and Snacks.picker.lsp_config then
    Snacks.picker.lsp_config()
  else
    vim.cmd("checkhealth vim.lsp")
  end
end, { desc = "LSP Info" })
