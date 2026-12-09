vim.g.base46_cache = vim.fn.stdpath "data" .. "/nvchad/base46/"
vim.g.mapleader = " "

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "nvchad.autocmds"

vim.schedule(function()
  require "user.mappings"
end)

local original_open = vim.ui.open

local function resolve_local_path(path)
  local expanded = vim.fn.expand(path)

  -- Already absolute (also covers ~ and $VAR expansions)
  if expanded:match("^/") then
    return expanded
  end

  local bufname = vim.api.nvim_buf_get_name(0)
  if bufname ~= "" then
    local candidate = vim.fs.joinpath(vim.fn.fnamemodify(bufname, ":h"), expanded)
    if vim.uv.fs_stat(candidate) then
      return candidate
    end
  end

  return expanded
end

vim.ui.open = function(path, opts)
  -- Decode file:// URIs so they can be handled like local paths
  if path:match("^file://") then
    path = vim.uri_to_fname(path)
  end

  -- URLs and other schemes go straight to the default handler
  if path:match("^[a-zA-Z][a-zA-Z0-9+.-]*://") then
    return original_open(path, opts)
  end

  local resolved = resolve_local_path(path)

  if vim.fn.filereadable(resolved) == 1 then
    local mime = vim.fn.system({ "file", "--mime-type", "-b", resolved }):gsub("%s+", "")

    if mime:match("^text/") or mime == "application/json" or mime == "inode/x-empty" then
      vim.cmd.edit(vim.fn.fnameescape(resolved))
      return
    end
  end

  -- Pass the resolved path so binaries/directories found next to the
  -- buffer also open correctly.
  return original_open(resolved, opts)
end
