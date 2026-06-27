local has_image_tools = vim.fn.has("win32") == 0
  and vim.fn.executable("kitty") == 1
  and (vim.fn.executable("magick") == 1 or vim.fn.executable("convert") == 1)

return {
  {
    "3rd/image.nvim",
    enabled = has_image_tools,
    event = "VeryLazy",
    opts = {
      backend = "kitty",
      processor = "magick_cli",
      hijack_file_patterns = {
        "*.png",
        "*.jpg",
        "*.jpeg",
        "*.gif",
        "*.webp",
        "*.avif",
      },
      integrations = {
        markdown = {
          enabled = true,
        },
      },
    },
  },
}
