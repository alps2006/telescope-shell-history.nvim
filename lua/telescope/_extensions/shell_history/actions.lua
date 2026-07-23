local util = require('telescope._extensions.shell_history.util')

local M = {}

-- Execute cmd with executor
M.execute_cmd = function(cmd, executor)
    vim.cmd(executor .. ' ' .. cmd)
end

-- Open the command-line prefilled with executor + command, without executing it.
M.prefill_cmd = function(cmd, executor)
    local text = executor .. ' ' .. cmd
    local keys = vim.api.nvim_replace_termcodes(':' .. text, true, false, true)
    -- feed the prefilled command-line; user can edit/confirm with <CR>
    vim.api.nvim_feedkeys(keys, 'n', false)
end

-- Copy cmd to the unnamed and system clipboard registers.
M.copy_cmd = function(cmd, _)
    vim.fn.setreg('"', cmd)
    vim.fn.setreg('+', cmd)
end

return M