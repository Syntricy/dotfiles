vim.g.mapleader = " "
vim.keymap.set("n", "<leader>cd", vim.cmd.Ex)

vim.keymap.set("n", "<leader>rp", function()
  vim.cmd("write")
  vim.cmd("split | terminal python3 %")
end, { desc = "Run Python file" })

vim.keymap.set("n", "<leader>gx", function()
  local file = vim.fn.expand("%:p")
  if file == "" then
    vim.notify("Current buffer has no file path", vim.log.levels.WARN)
    return
  end
  vim.cmd("write")
  vim.ui.open(file)
end, { desc = "Open current file in browser" })
