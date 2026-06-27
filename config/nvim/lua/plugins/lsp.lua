return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      codelens = {
        enabled = true,
      },
      servers = {
        ocamllsp = {
          mason = false,
          settings = {
            codelens = {
              enable = true,
            },
          },
        },
      },
    },
  },
}
