return {
    {
        "nvim-telescope/telescope.nvim",

        dependencies = {
            "nvim-lua/plenary.nvim"
        },

        config = function()
            local symlink_targets = {}

            local function workspace_path(path)
                local cwd = vim.loop.cwd()
                if not symlink_targets[cwd] then
                    local targets = {}
                    for name, type in vim.fs.dir(cwd) do
                        if type == "link" then
                            local real = vim.loop.fs_realpath(cwd .. "/" .. name)
                            if real then
                                targets[real] = cwd .. "/" .. name
                            end
                        end
                    end
                    symlink_targets[cwd] = targets
                end
                for real, link in pairs(symlink_targets[cwd]) do
                    if path:sub(1, #real + 1) == real .. "/" then
                        return link .. path:sub(#real + 1)
                    end
                end
                return path
            end

            require('telescope').setup({
                defaults = {
                    vimgrep_arguments = {
                        "rg", "--color=never", "--no-heading", "--with-filename",
                        "--line-number", "--column", "--smart-case", "--follow",
                    },
                },
                pickers = {
                    find_files = {
                        follow = true,
                    }
                },
                extensions = {
                    recent_files = {
                        only_cwd = true,
                        transform_file_path = workspace_path,
                    }
                }
            })

            local builtin = require('telescope.builtin')
            vim.keymap.set('n', '<leader>pf', builtin.find_files, {})
            vim.keymap.set('n', '<leader>tt', builtin.diagnostics, {})
            vim.keymap.set('n', '<leader>pe', builtin.lsp_dynamic_workspace_symbols, {})
            vim.keymap.set('n', '<leader>pws', function()
                local word = vim.fn.expand("<cword>")
                builtin.grep_string({ search = word })
            end)
            vim.keymap.set('n', '<leader>pWs', function()
                local word = vim.fn.expand("<cWORD>")
                builtin.grep_string({ search = word })
            end)
            vim.keymap.set('n', '<leader>ps', function()
                builtin.grep_string({ search = vim.fn.input("Grep > ") })
            end)
            vim.keymap.set('n', '<leader>vh', builtin.help_tags, {})
        end
    },

    {
        "smartpde/telescope-recent-files",
        dependencies = {
            "nvim-telescope/telescope.nvim"
        },

        config = function()
            require("telescope").load_extension("recent_files")

            vim.api.nvim_set_keymap("n", "<leader>e",
            [[<cmd>lua require('telescope').extensions.recent_files.pick()<CR>]],
            {noremap = true, silent = true})
        end
    }
}

