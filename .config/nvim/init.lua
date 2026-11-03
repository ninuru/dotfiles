require("config")
require("set")
require("remap")

require("lazy_init")

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd
local custom_group = augroup('Custom', {})

vim.filetype.add({
    extension = {
        templ = 'templ',
        conf = 'dosini',
    },
    pattern = {
        ['.*%.%.latest'] = function(path, bufnr)
            return vim.filetype.match({ filename = (path:gsub('%.%.latest$', '')), buf = bufnr })
        end,
    },
})

autocmd('TextYankPost', {
    group = yank_group,
    pattern = '*',
    callback = function()
        vim.highlight.on_yank({
            higroup = 'IncSearch',
            timeout = 40,
        })
    end,
})

autocmd({ "BufWritePre" }, {
    group = custom_group,
    pattern = "*",
    command = [[%s/\s\+$//e]],
})

autocmd('LspAttach', {
    group = custom_group,
    callback = function(e)
        local opts = { buffer = e.buf }
        vim.keymap.set("n", "gd", function() vim.lsp.buf.definition() end, opts)
        vim.keymap.set("n", "gD", function() vim.lsp.buf.type_definition() end, opts)
        vim.keymap.set("n", "K", function() vim.lsp.buf.hover() end, opts)
        vim.keymap.set("n", "<leader>vws", function() vim.lsp.buf.workspace_symbol() end, opts)
        vim.keymap.set("n", "<leader>vd", function() vim.diagnostic.open_float() end, opts)
        vim.keymap.set("n", "<leader>vca", function() vim.lsp.buf.code_action() end, opts)
        vim.keymap.set("n", "<leader>vrr", function() vim.lsp.buf.references() end, opts)
        vim.keymap.set("n", "<leader>vrn", function() vim.lsp.buf.rename() end, opts)
        vim.keymap.set("n", "<leader>vi", function() vim.lsp.buf.implementation() end, opts)
        vim.keymap.set("n", "<leader>vo", function() vim.lsp.buf.declaration() end, opts)
        vim.keymap.set("n", "<C-p>", function() vim.lsp.buf.signature_help() end, opts)
        vim.keymap.set("i", "<C-p>", function() vim.lsp.buf.signature_help() end, opts)
        vim.keymap.set("n", "[d", function() vim.diagnostic.goto_next() end, opts)
        vim.keymap.set("n", "]d", function() vim.diagnostic.goto_prev() end, opts)

        vim.keymap.set("n", "<C-M-K>", function()
          local params = vim.lsp.util.make_position_params()
          vim.lsp.buf_request(0, "textDocument/hover", params, function(err, result, ctx, config)
            if err or not result or not result.contents then return end

            -- open a vertical split and use a scratch buffer
            vim.api.nvim_open_win(0, false, {
              split = 'left',
              win = 0
            })


            local buf = vim.api.nvim_create_buf(false, true)
            vim.api.nvim_win_set_buf(0, buf)

            local markdown_lines = vim.lsp.util.convert_input_to_markdown_lines(result.contents)
            vim.api.nvim_buf_set_lines(buf, 0, -1, false, markdown_lines)
            vim.bo[buf].filetype = "markdown"
          end)
        end, { buffer = 0 })
    end
})

-- TODO: Learn how to use nvim's filetype configurations
autocmd("FileType", {
    group = custom_group,
    pattern = "perl",
    callback = function()
        vim.opt_local.iskeyword:remove(":")
        -- vim.opt_local.iskeyword:remove("_")
    end,
})


local function set_bg(groups, bg)
    for _, g in ipairs(groups) do
        local hl = vim.api.nvim_get_hl(0, { name = g, link = false })
        hl.bg = bg
        vim.api.nvim_set_hl(0, g, hl)
    end
end

local editor_groups = {
    "Normal", "NormalNC", "MsgArea", "MsgSeparator",
    "LineNr", "LineNrAbove", "LineNrBelow", "CursorLineNr",
    "SignColumn", "FoldColumn", "CursorLineSign", "CursorLineFold",
}

local menu_groups = {
    "NormalFloat", "FloatBorder", "FloatTitle", "WildMenu",
    "Pmenu", "PmenuSbar", "PmenuExtra", "PmenuKind",
    "NvimTreeNormal", "NvimTreeNormalNC", "NvimTreeEndOfBuffer", "NvimTreeSignColumn",
    "LazyNormal", "MasonNormal", "WhichKeyNormal", "WhichKeyBorder",
    "TroubleNormal", "TroubleNormalNC", "DiagnosticFloatingHint",
}

local telescope_groups = {
    "TelescopeNormal", "TelescopeBorder", "TelescopeTitle",
    "TelescopePromptNormal", "TelescopePromptBorder", "TelescopePromptTitle",
    "TelescopeResultsNormal", "TelescopeResultsBorder", "TelescopeResultsTitle",
    "TelescopePreviewNormal", "TelescopePreviewBorder", "TelescopePreviewTitle",
}

local function apply_bg()
    local ok, cfg = pcall(require, "config")
    if not ok then return end
    local o = cfg.overrides()
    if o.editor then set_bg(editor_groups, o.editor) end
    if o.menu then set_bg(menu_groups, o.menu) end
    if o.menu or o.editor then set_bg(telescope_groups, o.menu or o.editor) end
    vim.api.nvim_set_hl(0, "@lsp.type.variable.rust", {})
    vim.api.nvim_set_hl(0, "@lsp.typemod.variable.mutable.rust", { italic = true })
end

autocmd('ColorScheme', {
    group    = custom_group,
    callback = apply_bg,
})

apply_bg()

vim.api.nvim_create_user_command("Bg", function(opts)
    local kind, value = opts.fargs[1], opts.fargs[2]
    if kind ~= "editor" and kind ~= "menu" then
        vim.notify("usage: Bg editor|menu <#rrggbb|none|reset>", vim.log.levels.ERROR)
        return
    end
    local cfg = require("config")
    local scheme = vim.g.colors_name
    local overrides = cfg.colorscheme_overrides[scheme] or {}
    if value == nil or value == "reset" then
        value = (cfg.colorscheme_overrides._ or {})[kind]
    elseif value == "none" then
        value = "NONE"
    end
    local updated = vim.tbl_extend("force", {}, overrides)
    updated[kind] = value
    cfg.colorscheme_overrides[scheme] = updated
    vim.cmd.colorscheme(scheme)
    vim.notify(string.format("%s %s = %s", scheme, kind, tostring(value)))
end, {
    nargs = "+",
    complete = function(_, line)
        if #vim.split(line, "%s+") <= 2 then return { "editor", "menu" } end
        return { "none", "reset" }
    end,
})

require("tabs").setup()
