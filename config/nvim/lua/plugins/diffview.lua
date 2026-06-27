local function codediff(args)
  return function()
    vim.cmd("CodeDiff " .. args)
  end
end

return {
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    keys = {
      { "<leader>gd", codediff("--side-by-side"), desc = "CodeDiff" },
      { "<leader>gD", codediff("HEAD --side-by-side"), desc = "CodeDiff Against HEAD" },
      { "<leader>gh", codediff("history % --side-by-side"), desc = "CodeDiff File History" },
      { "<leader>gH", codediff("history --side-by-side"), desc = "CodeDiff Repo History" },
      {
        "<leader>gq",
        function()
          local lifecycle = require("codediff.ui.lifecycle")
          if lifecycle.get_session(vim.api.nvim_get_current_tabpage()) then
            vim.cmd("CodeDiff")
          else
            vim.notify("Not in a CodeDiff tab", vim.log.levels.INFO)
          end
        end,
        desc = "Close Diff View",
      },
    },
    opts = {
      diff = {
        layout = "side-by-side",
      },
      keymaps = {
        view = {
          toggle_layout = false,
        },
      },
      explorer = {
        view_mode = "list",
      },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = function(_, opts)
      local on_attach = opts.on_attach

      opts.on_attach = function(buffer)
        if on_attach then
          on_attach(buffer)
        end

        vim.keymap.set("n", "<leader>ghd", codediff("file HEAD --side-by-side"), {
          buffer = buffer,
          desc = "CodeDiff This",
          silent = true,
        })
        vim.keymap.set("n", "<leader>ghD", codediff("file HEAD~1 --side-by-side"), {
          buffer = buffer,
          desc = "CodeDiff This ~",
          silent = true,
        })
      end
    end,
  },
}
