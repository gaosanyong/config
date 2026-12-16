-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local function map_run_cpp(buf)
  vim.keymap.set("n", "<leader>r", function()
    local ft = vim.bo[buf].filetype
    local compiler = (ft == "c") and "clang -std=c23" or "clang++ -std=c++23"

    local file = vim.api.nvim_buf_get_name(buf)
    local tmp = false
    if file == "" then
      tmp = true
      file = vim.fn.tempname() .. (ft == "c" and ".c" or ".cpp")
      local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
      vim.fn.writefile(lines, file)
    else
      if vim.bo[buf].modified then
        vim.api.nvim_buf_call(buf, function()
          vim.cmd("silent write")
        end)
      end
    end
    local out = vim.fn.shellescape(vim.fn.fnamemodify(file, ":r"))
    file = vim.fn.shellescape(file)
    local cleanup = tmp and string.format("; rm -f %s %s", file, out) or ""
    local cmd = string.format("%s %s -Wall -Wextra -o %s && %s%s", compiler, file, out, out, cleanup)

    -- Uses LazyVim's built-in snacks terminal
    if Snacks and Snacks.terminal then
      -- auto_close = false keeps the output visible after the program exits
      Snacks.terminal.open(cmd, { interactive = true, auto_close = false })
    else
      vim.cmd("split | terminal " .. cmd)
    end
  end, { buffer = buf, desc = "Run C/C++ in Terminal" })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  callback = function(event)
    map_run_cpp(event.buf)
  end,
})

-- This file loads on VeryLazy, after FileType already fired for the file nvim was started with
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains({ "c", "cpp" }, vim.bo[buf].filetype) then
    map_run_cpp(buf)
  end
end

-- Type ;; in insert mode to put a semicolon at the end of the line
vim.keymap.set("i", ";;", "<Esc>A;", { desc = "Append semicolon to end of line" })

-- Open terminal in the current file's directory
vim.keymap.set("n", "<c-/>", function()
  Snacks.terminal(nil, { cwd = vim.fn.expand("%:p:h") })
end, { desc = "Terminal (Current File Dir)" })

-- Map <c-_> as well (many terminals send <c-_> when you press Ctrl+/)
vim.keymap.set("n", "<c-_>", function()
  Snacks.terminal(nil, { cwd = vim.fn.expand("%:p:h") })
end, { desc = "which_key_ignore" })
