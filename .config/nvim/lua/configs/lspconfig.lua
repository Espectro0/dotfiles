require("nvchad.configs.lspconfig").defaults()

local servers = {
  "basedpyright", -- Python: tipos, autocompletado, ir a definición
  "ruff",         -- Python: linter rápido
  "gopls",        -- Go
  "jdtls",        -- Java
}
vim.lsp.enable(servers)

-- ruff se encarga del lint; basedpyright solo de tipos
vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      analysis = { typeCheckingMode = "standard" },
    },
  },
})

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      gofumpt = false,
      usePlaceholders = true,
      staticcheck = true,
      analyses = { unusedparams = true, shadow = true },
    },
  },
})

-- read :h vim.lsp.config for changing options of lsp servers
