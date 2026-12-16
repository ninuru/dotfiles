return {
    {
        "nvim-tree/nvim-tree.lua",
        config = function()
            -- disable netrw at the very start of your init.lua
            -- vim.g.loaded_netrw = 1
            -- vim.g.loaded_netrwPlugin = 1

            -- OR setup with some options
            require("nvim-tree").setup({
                update_focused_file = {
                    enable      = true,
                    update_cwd  = false,
                    ignore_list = {}
                },
                sort = {
                    sorter = "case_sensitive",
                },
                view = {
                    width = 40,
                    number = false,
                    relativenumber = false,
                    signcolumn = "no",
                },
                renderer = {
                    group_empty = true,
                    highlight_opened_files = "name",
                    highlight_git = "name",
                    icons = {
                        glyphs = {
                            folder = {
                                arrow_closed = "\u{f105}",
                                arrow_open = "\u{f107}",
                                default = "\u{f07b}",
                                open = "\u{f07c}",
                                empty = "\u{f114}",
                                empty_open = "\u{f115}",
                            },
                            git = {
                                unstaged = "\u{f444}",
                                staged = "",
                                unmerged = "\u{f419}",
                                renamed = "",
                                untracked = "\u{f067}",
                                deleted = "",
                                ignored = "\u{f474}",
                            },
                        },
                    },
                },
                filters = {
                    custom = {
                        "^\\.git$"
                    },
                    dotfiles = false,
                },
            })
        end
    }
}
