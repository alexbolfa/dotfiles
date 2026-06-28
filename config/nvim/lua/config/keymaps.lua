local map = vim.keymap.set

local function root()
  return LazyVim.root()
end

local function terminal_root()
  Snacks.terminal(nil, { cwd = root() })
end

local function focus_terminal_root()
  Snacks.terminal.focus(nil, { cwd = root() })
end

for i = 1, 9 do
  local go_to_buffer = function()
    vim.cmd("BufferLineGoToBuffer " .. i)
  end

  map("n", ("<leader>%d"):format(i), go_to_buffer, { desc = "Go to Buffer " .. i })
  map("n", ("<C-%d>"):format(i), go_to_buffer, { desc = "Go to Buffer " .. i })
end

map("n", "<leader>bd", function()
  Snacks.bufdelete()
end, { desc = "Delete Buffer" })
map("n", "<D-w>", function()
  Snacks.bufdelete()
end, { desc = "Delete Buffer" })
map("n", "\27[119;9u", function()
  Snacks.bufdelete()
end, { desc = "Delete Buffer" })

map("n", "<leader>fT", function()
  Snacks.terminal()
end, { desc = "Terminal (cwd)" })
map("n", "<leader>ft", terminal_root, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<C-/>", focus_terminal_root, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<C-_>", focus_terminal_root, { desc = "which_key_ignore" })
map({ "n", "t" }, "<D-j>", focus_terminal_root, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "\27[106;9u", focus_terminal_root, { desc = "Terminal (Root Dir)" })

local function send_shift_enter_to_terminal()
  local channel = vim.b.terminal_job_id
  if channel then
    vim.api.nvim_chan_send(channel, "\27[13;2u")
  end
end

map("t", "<S-CR>", send_shift_enter_to_terminal, { desc = "Send Shift+Enter" })
map("t", "\27[13;2u", send_shift_enter_to_terminal, { desc = "Send Shift+Enter" })

local function cycle_floating_window()
  local current = vim.api.nvim_get_current_win()
  local floats = vim.tbl_filter(function(win)
    local config = vim.api.nvim_win_get_config(win)
    return config.relative ~= "" and config.focusable ~= false
  end, vim.api.nvim_tabpage_list_wins(0))

  table.sort(floats)

  for index, win in ipairs(floats) do
    if win == current then
      vim.api.nvim_set_current_win(floats[index % #floats + 1])
      return
    end
  end

  if #floats > 0 then
    vim.api.nvim_set_current_win(floats[1])
  else
    vim.cmd("wincmd w")
  end
end

map({ "n", "t" }, "<C-g>", cycle_floating_window, { desc = "Cycle Floating Window" })
map("n", "<leader>fw", cycle_floating_window, { desc = "Cycle Floating Window" })

local function toggle_comment()
  local line = vim.api.nvim_get_current_line()

  if line:match("^%s*$") then
    local indent = line:match("^%s*") or ""
    local commentstring = vim.bo.commentstring ~= "" and vim.bo.commentstring or "%s"
    local before, after = commentstring:match("^(.*)%%s(.*)$")

    before = before or commentstring
    after = after or ""

    vim.api.nvim_set_current_line(indent .. before .. after)
    vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), #indent + #before })
    vim.cmd("startinsert")
    return
  end

  vim.api.nvim_feedkeys(vim.keycode("gcc"), "m", false)
end

map("n", "<leader>cc", toggle_comment, { desc = "Toggle Comment" })
map("x", "<leader>cc", "gc", { desc = "Toggle Comment", remap = true })
map("n", "<D-/>", toggle_comment, { desc = "Toggle Comment" })
map("n", "\27[47;9u", toggle_comment, { desc = "Toggle Comment" })
map("x", "<D-/>", "gc", { desc = "Toggle Comment", remap = true })
map("x", "\27[47;9u", "gc", { desc = "Toggle Comment", remap = true })

local function copy_mouse_selection_to_clipboard()
  local unnamed = vim.fn.getreg('"')
  local unnamed_type = vim.fn.getregtype('"')

  vim.cmd([[silent! normal! "+y]])
  vim.fn.setreg('"', unnamed, unnamed_type)
  vim.cmd([[normal! gv]])
end

map("x", "<LeftRelease>", copy_mouse_selection_to_clipboard, { desc = "Copy Mouse Selection" })

map("n", "<A-Up>", "<cmd>move .-2<cr>==", { desc = "Move Line Up" })
map("n", "<A-Down>", "<cmd>move .+1<cr>==", { desc = "Move Line Down" })
map("i", "<A-Up>", "<esc><cmd>move .-2<cr>==gi", { desc = "Move Line Up" })
map("i", "<A-Down>", "<esc><cmd>move .+1<cr>==gi", { desc = "Move Line Down" })
map("x", "<A-Up>", ":move '<-2<cr>gv=gv", { desc = "Move Selection Up" })
map("x", "<A-Down>", ":move '>+1<cr>gv=gv", { desc = "Move Selection Down" })
