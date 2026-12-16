local M = {
    -- List colorschemes I favorise:
    -- colorscheme = "rose-pine",
    -- colorscheme = "jellybeans-nvim",
    -- colorscheme = "jb",
    colorscheme = "kanagawa",
    colorscheme_overrides = {
        _ = {
            menu = "#000000",
            editor = "#0B0B0B",
            --menu = "#0C0C0D",
            --editor = "#0F1011",
        },
        jb = {
            -- editor = "#0F1011",
            -- menu = "#23252E",
        }
    },
}

function M.overrides()
    local o = M.colorscheme_overrides or {}
    return vim.tbl_extend("force", o._ or {}, o[vim.g.colors_name] or {})
end

return M;
