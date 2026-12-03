return {
  bashls = {},
  -- library/types come from lazydev.nvim (plugins/code.lua)
  lua_ls = {},
  jsonls = {
    settings = {
      json = {
        schemas = require("schemastore").json.schemas(),
        validate = { enable = true },
      },
    },
  },
  html = {},
  cssls = {},
  cssmodules_ls = {
    init_options = {
      camelCase = "dashes",
    },
  },
  css_variables = {},
  emmet_ls = {
    filetypes = {
      "html",
      "typescriptreact",
      "javascriptreact",
      "css",
      --"less",
      --"sass",
      "scss",
    },
  },
  -- native TypeScript 7 server (`tsc --lsp`), replaces ts_ls
  -- 7.0.2 gaps: few code actions; documentHighlight (]w / [w) finds only
  -- keywords, not symbols, when the project path contains "@" — use * / # there
  tsc = {},
  -- nvim-lspconfig default already prefers <root>/node_modules/.bin/biome
  -- biome = { cmd = { vim.fn.getcwd() .. "/node_modules/.bin/biome", "lsp-proxy" }, },
  biome = {},
  graphql = {},
}
