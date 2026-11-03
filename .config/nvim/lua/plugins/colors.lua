local config = require('../config')

return {
    {
        "folke/todo-comments.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        opts = {
            -- your configuration comes here
            -- or leave it empty to use the default settings
            -- refer to the configuration section below
        }
    },
    { "projekt0n/github-nvim-theme" },
    { "sainnhe/gruvbox-material" },
    { "morhetz/gruvbox" },
    { "nickkadutskyi/jb.nvim" },
    {
        "rose-pine/neovim",
        config = function()
            require("rose-pine").setup({
                styles = { italic = false },
            })
        end,
    },
    { "rebelot/kanagawa.nvim" },
    { "arturgoms/moonbow.nvim", },
    { "aktersnurra/no-clown-fiesta.nvim", },
    { "morhetz/gruvbox", },
    { "folke/tokyonight.nvim", },
    { "tiagovla/tokyodark.nvim", },
    { "AlexvZyl/nordic.nvim", },
    { "Mofiqul/vscode.nvim", },
    { "martinsione/darkplus.nvim", },
    { "oxfist/night-owl.nvim", },
    { "vague2k/vague.nvim", },
    { "ficcdaf/ashen.nvim", },
    { "navarasu/onedark.nvim", },
    { "olimorris/onedarkpro.nvim", },
    { "sainnhe/everforest", },
    { "ember-theme/nvim", },
    { "niyabits/calvera-dark.nvim", },
    { "ramojus/mellifluous.nvim", },
    { "ayu-theme/ayu-vim", },
    {
        "blazkowolf/gruber-darker.nvim",
        config = function()
            vim.api.nvim_create_autocmd("ColorScheme", {
                pattern = "gruber-darker",
                callback = function()
                    vim.cmd("highlight String gui=NONE")
                    vim.cmd("highlight GruberDarkerYellowBold gui=NONE")
                end,
            })
        end
    },
    {
        "Mofiqul/dracula.nvim",
        dependencies = { "rktjmp/lush.nvim" }
    },
    {
        "EdenEast/nightfox.nvim",
        config = function()
            require('nightfox').setup({
                options = {
                    transparent = false,     -- Disable setting background
                    terminal_colors = false, -- Set terminal colors (vim.g.terminal_color_*) used in `:terminal`
                },
                palettes = {
                    terafox = {
                        bg1 = "#1c1c1c",  -- Black background
                        bg0 = "#2c2c2c",  -- Alt backgrounds (floats, statusline, ...)
                        bg3 = "#2c2c2c",  -- 55% darkened from stock
                        sel0 = "#2c2c2c", -- 55% darkened from stock
                    },
                },
            })
        end,
    },
    {
        "metalelf0/jellybeans-nvim",
        dependencies = { "rktjmp/lush.nvim" },
        config = function()
            vim.api.nvim_create_autocmd("ColorScheme", {
                pattern = "jellybeans-nvim",
                callback = function()
                    vim.api.nvim_set_hl(0, "special", { fg = "#7998c2" })
                    vim.api.nvim_set_hl(0, "type", { fg = "#ffb964" })
                end,
            })
        end
    },

    {
        "wtfox/jellybeans.nvim",
        lazy = false,
        priority = 1000,
        opts = {},
    },

    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000,
        opts = {
            no_italic = true,
            term_colors = true,
            transparent_background = false,
            styles = {
                comments = {},
                conditionals = {},
                loops = {},
                functions = {},
                keywords = {},
                strings = {},
                variables = {},
                numbers = {},
                booleans = {},
                properties = {},
                types = {},
            },
            color_overrides = {
                all = {
                    base = "#181926",
                },
                -- mocha = {
                --     base = "#000000",
                --     mantle = "#000000",
                --     crust = "#000000",
                -- },
            },
            integrations = {
            },
        },

    },
    {
        "xiantang/darcula-dark.nvim",
        config = function()
            -- setup must be called before loading
            require("darcula").setup({
                override = function(c)
                    return {
                        background = "#333333",
                        dark = "#000000"
                    }
                end,
                opt = {
                    integrations = {
                        telescope = false,
                        lualine = true,
                        lsp_semantics_token = true,
                        nvim_cmp = true,
                        dap_nvim = true,
                    },
                },
            })
        end,
    },
    {
        'nvim-lualine/lualine.nvim',
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        config = function()
            local function hl(name, attr)
                local h = vim.api.nvim_get_hl(0, { name = name, link = false })
                return h[attr] and string.format("#%06x", h[attr]) or nil
            end

            local function flat_theme()
                local bg = config.overrides().editor or hl("Normal", "bg") or "NONE"
                local fg = hl("Normal", "fg")
                local dim = hl("Comment", "fg") or fg
                local function mode(color)
                    return {
                        a = { fg = color or fg, bg = bg, gui = "bold" },
                        b = { fg = fg, bg = bg },
                        c = { fg = dim, bg = bg },
                    }
                end
                return {
                    normal = mode(hl("Function", "fg")),
                    insert = mode(hl("String", "fg")),
                    visual = mode(hl("Keyword", "fg")),
                    replace = mode(hl("DiagnosticError", "fg")),
                    command = mode(hl("Constant", "fg")),
                    terminal = mode(hl("Special", "fg")),
                    inactive = mode(dim),
                }
            end

            require("lualine").setup({
                options = {
                    theme = flat_theme,
                    globalstatus = true,
                    component_separators = { left = "\u{2502}", right = "\u{2502}" },
                    section_separators = { left = "", right = "" },
                },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = { "branch", "diff", "diagnostics" },
                    lualine_c = { { "filename", path = 1 } },
                    lualine_x = { { "lsp_status", icon = "", symbols = { done = "" } } },
                    lualine_y = {},
                    lualine_z = { "location" },
                },
            })
        end
    },
}
