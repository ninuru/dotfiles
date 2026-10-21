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
                                staged = "\u{f42e}",
                                unmerged = "\u{f419}",
                                renamed = "\u{f45a}",
                                untracked = "\u{f067}",
                                deleted = "\u{f068}",
                                ignored = "\u{f474}",
                            },
                        },
                    },
                },
                filters = {
                    dotfiles = true,
                },
            })
        end
    }
}
