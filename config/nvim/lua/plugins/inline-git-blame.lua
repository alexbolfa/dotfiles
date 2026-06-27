return {
  {
    "yt20chill/inline_git_blame.nvim",
    event = "BufReadPost",
    cmd = {
      "InlineGitBlameEnable",
      "InlineGitBlameDisable",
      "InlineGitBlameToggle",
    },
    opts = {
      autocmd = false,
    },
    config = function(_, opts)
      local blame = require("inline_git_blame")
      blame.setup(opts)

      vim.g.inline_git_blame_enabled = vim.g.inline_git_blame_enabled ~= false

      local function set_enabled(enabled)
        vim.g.inline_git_blame_enabled = enabled

        if enabled then
          blame.inline_blame_current_line()
          vim.notify("Inline git blame enabled", vim.log.levels.INFO)
        else
          blame.clear_blame()
          vim.notify("Inline git blame disabled", vim.log.levels.INFO)
        end
      end

      vim.api.nvim_create_user_command("InlineGitBlameEnable", function()
        set_enabled(true)
      end, {})

      vim.api.nvim_create_user_command("InlineGitBlameDisable", function()
        set_enabled(false)
      end, {})

      vim.api.nvim_create_user_command("InlineGitBlameToggle", function()
        set_enabled(not vim.g.inline_git_blame_enabled)
      end, {})

      local group = vim.api.nvim_create_augroup("InlineGitBlame", { clear = true })
      local timer
      local uv = vim.uv or vim.loop

      vim.api.nvim_create_autocmd("CursorHold", {
        group = group,
        desc = "Show inline git blame for the current line",
        callback = function()
          if not vim.g.inline_git_blame_enabled then
            return
          end

          if timer then
            timer:stop()
            timer:close()
          end

          timer = uv.new_timer()
          timer:start(
            150,
            0,
            vim.schedule_wrap(function()
              if vim.g.inline_git_blame_enabled then
                blame.inline_blame_current_line()
              end
            end)
          )
        end,
      })

      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        group = group,
        desc = "Clear inline git blame on cursor move",
        callback = function()
          blame.clear_blame()
        end,
      })
    end,
    keys = {
      { "<leader>gt", "<cmd>InlineGitBlameToggle<cr>", desc = "Toggle Inline Git Blame" },
    },
  },
}
