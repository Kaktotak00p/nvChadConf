-- ~/.config/nvim/lua/custom/configs/lspconfig.lua

-- 1) pull in NVChad’s built‑in on_attach, on_init, capabilities
local nvlsp = require("nvchad.configs.lspconfig")
nvlsp.defaults()

-- 2) *enable* semantic‑token support in the client capabilities
nvlsp.capabilities.textDocument.semanticHighlightingCapabilities = {
  semanticHighlighting = true
}

local lspconfig = require("lspconfig")

-- 3) list all your servers
local servers = {
  "html",
  "cssls",
  "glsl_analyzer",
  "tailwindcss",
  "svelte",
  "clangd",
}

-- 4) loop‑setup each, with special args for clangd
for _, srv in ipairs(servers) do
  if srv == "clangd" then
    lspconfig.clangd.setup {
      on_attach    = nvlsp.on_attach,
      on_init      = nvlsp.on_init,
      capabilities = nvlsp.capabilities,
      cmd          = { "clangd", "--background-index", "--clang-tidy" },
      filetypes    = { "c", "cpp", "objc", "objcpp" },
      root_dir     = require("lspconfig.util").root_pattern("compile_commands.json", ".git"),
    }
  else
    lspconfig[srv].setup {
      on_attach    = nvlsp.on_attach,
      on_init      = nvlsp.on_init,
      capabilities = nvlsp.capabilities,
    }
  end
end
