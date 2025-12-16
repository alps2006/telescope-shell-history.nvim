local has_telescope, telescope = pcall(require, 'telescope')
local main = require('telescope._extensions.shell_history.main')
local util = require('telescope._extensions.shell_history.util')

if not has_telescope then
    error('Require a Telescope plugin. Make sure you already installed it!')
end

return telescope.register_extension {
    setup = main.setup,
    exports = {
        shell_history = main.shell_history_picker,
    }
}
