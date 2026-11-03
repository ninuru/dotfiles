local M = {
    -- List colorschemes I favorise:
    -- colorscheme = "rose-pine",
    -- colorscheme = "jellybeans-nvim",
    -- colorscheme = "jb",
    colorscheme = "kanagawa",
    colorscheme_overrides = {
        _ = {
            --editor = "#000000",
            --editor = "#05080C",
            editor = "#030303",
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
