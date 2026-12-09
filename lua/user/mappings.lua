require "nvchad.mappings"
local map = vim.keymap.set


map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

map("n", "<Up>", "kzz")
map("n", "<Down>", "jzz")

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

map("n", "]c", function()
  if vim.wo.diff then return "]c" end
  vim.schedule(function() require("gitsigns").next_hunk() end)
  return "<Ignore>"
end, { expr = true, desc = "GitSigns: Next Hunk" })

map("n", "[c", function()
  if vim.wo.diff then return "[c" end
  vim.schedule(function() require("gitsigns").prev_hunk() end)
  return "<Ignore>"
end, { expr = true, desc = "GitSigns: Previous Hunk" })
