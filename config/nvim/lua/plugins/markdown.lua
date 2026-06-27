return {
  {
    "bngarren/checkmate.nvim",
    ft = "markdown",
    version = "~0.12.0",
    opts = {
      files = {
        "todo",
        "TODO",
        "todo.md",
        "TODO.md",
        "*.todo",
        "*.todo.md",
        vim.fn.expand("~/notes/*.md"),
      },
      ui = {
        picker = "snacks",
      },
      default_list_marker = "-",
      todo_states = {
        unchecked = {
          marker = "[ ]",
          order = 1,
        },
        checked = {
          marker = "[x]",
          order = 2,
        },
      },
      keys = {
        ["<leader>mx"] = {
          rhs = "<cmd>Checkmate toggle<cr>",
          desc = "Toggle checkbox",
          modes = { "n", "v" },
        },
        ["<leader>mn"] = {
          rhs = "<cmd>Checkmate create<cr>",
          desc = "New todo item",
          modes = { "n", "v" },
        },
        ["<leader>mc"] = {
          rhs = "<cmd>Checkmate check<cr>",
          desc = "Check todo item",
          modes = { "n", "v" },
        },
        ["<leader>mu"] = {
          rhs = "<cmd>Checkmate uncheck<cr>",
          desc = "Uncheck todo item",
          modes = { "n", "v" },
        },
        ["<leader>m="] = {
          rhs = "<cmd>Checkmate cycle_next<cr>",
          desc = "Next todo state",
          modes = { "n", "v" },
        },
        ["<leader>m-"] = {
          rhs = "<cmd>Checkmate cycle_previous<cr>",
          desc = "Previous todo state",
          modes = { "n", "v" },
        },
        ["<leader>ma"] = {
          rhs = "<cmd>Checkmate archive<cr>",
          desc = "Archive checked todos",
          modes = { "n" },
        },
        ["<leader>mf"] = {
          rhs = "<cmd>Checkmate select_todo<cr>",
          desc = "Find todo item",
          modes = { "n" },
        },
      },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-mini/mini.icons",
    },
    keys = {
      { "<leader>mt", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle Markdown Render" },
      { "<leader>mp", "<cmd>RenderMarkdown preview<cr>", desc = "Markdown Preview" },
    },
    opts = {
      anti_conceal = {
        ignore = {
          check_icon = true,
        },
      },
    },
  },
}
