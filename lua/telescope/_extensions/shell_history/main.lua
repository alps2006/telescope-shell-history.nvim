local pickers = require('telescope.pickers')
local finders = require('telescope.finders')
local conf = require('telescope.config').values
local actions = require('telescope.actions')
local action_state = require("telescope.actions.state")

local _util = require('telescope._extensions.shell_history.util')
local _actions = require('telescope._extensions.shell_history.actions')


local M = {}

local config = {
  executor = '!',
  mappings = {
    ['<Enter>'] = _actions.execute_cmd,
    ['<C-e>'] = _actions.prefill_cmd,
    ['<C-y>'] = _actions.copy_cmd,
  }
}

M.setup = function(extension_config)
  if extension_config then
    config = vim.tbl_deep_extend("force", config, extension_config)
  end
end

function M.shell_history_picker(opts)
  opts = opts or {}
  local history = _util.get_shell_history()

  pickers.new(opts, {
    prompt_title = "Shell History",
    finder = finders.new_table { results = history },
    sorter = conf.file_sorter(opts),
    attach_mappings = function(prompt_bufnr, map)
      local do_action = function(fn)
        actions.close(prompt_bufnr)
        local entry = action_state.get_selected_entry()
        local cmd = entry[1]
        fn(cmd, config.executor)
      end

      for key, value in pairs(config.mappings) do
        map('i', key, _util.partial(do_action, value))
      end

      return true
    end,
  }):find()
end

return M
