return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        enabled = false,
      },
      terminal = {
        win = {
          position = "float",
          width = 0.9,
          height = 0.85,
          border = "rounded",
          backdrop = 60,
        },
      },
      picker = {
        sources = {
          command_palette = {
            title = "Commands",
            multi = { "command_history", "commands" },
          },
        },
      },
    },
    keys = {
      { "<leader>:", function() Snacks.picker.pick("command_palette") end, desc = "Commands" },
      { "<leader>sc", function() Snacks.picker.pick("command_palette") end, desc = "Commands" },
      { "<leader>sC", function() Snacks.picker.pick("command_palette") end, desc = "Commands" },
    },
  },
}
