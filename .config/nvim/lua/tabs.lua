local M = {}

local disabled = {
    NvimTree = true, qf = true, fugitive = true, undotree = true, diff = true, dbui = true, trouble = true,
    dbout = true, fugitiveblame = true, git = true, gitcommit = true, help = true,
}
local expr = "%{%v:lua.Tabs.render()%}"
local titles = { NvimTree = "%#TabsTitle#  EXPLORER" }
local modified = " \u{25CF}"
local close_icon = "\u{f00d}"
local slant_l, slant_r = "\u{e0ba}", "\u{e0bc}"
local icon_hls = {}
local tab_bg = {}

local function get(name, attr)
    return vim.api.nvim_get_hl(0, { name = name, link = false })[attr]
end

local function blend(a, b, t)
    local out = 0
    for _, s in ipairs({ 65536, 256, 1 }) do
        local x, y = math.floor(a / s) % 256, math.floor(b / s) % 256
        out = out + math.floor(x + (y - x) * t + 0.5) * s
    end
    return out
end

local function set_hls()
    icon_hls = {}
    local dark = vim.o.background == "dark"
    local bg = get("Normal", "bg")
    local base = bg or (dark and 0x000000 or 0xffffff)
    local fg = get("Normal", "fg") or (dark and 0xffffff or 0x000000)
    local dim = get("Comment", "fg") or blend(base, fg, 0.5)
    local ok, cfg = pcall(require, "config")
    local o = ok and cfg.overrides() or {}
    local menu = o.menu and tonumber(o.menu:sub(2), 16)
    tab_bg = { A = blend(base, fg, 0.12), I = menu or blend(base, fg, 0.05) }
    vim.api.nvim_set_hl(0, "TabsFill", { fg = dim, bg = bg })
    vim.api.nvim_set_hl(0, "TabsA", { fg = fg, bg = tab_bg.A, bold = true })
    vim.api.nvim_set_hl(0, "TabsI", { fg = dim, bg = tab_bg.I })
    vim.api.nvim_set_hl(0, "TabsTitle", { fg = dim, bg = tab_bg.I, bold = true })
    vim.api.nvim_set_hl(0, "TabsEdgeA", { fg = tab_bg.A, bg = bg })
    vim.api.nvim_set_hl(0, "TabsEdgeI", { fg = tab_bg.I, bg = bg })
    vim.api.nvim_set_hl(0, "NvimTreeNormal", { fg = fg, bg = tab_bg.I })
    vim.api.nvim_set_hl(0, "NvimTreeNormalNC", { fg = fg, bg = tab_bg.I })
    vim.api.nvim_set_hl(0, "NvimTreeEndOfBuffer", { fg = tab_bg.I, bg = tab_bg.I })
    vim.api.nvim_set_hl(0, "NvimTreeWinSeparator", { fg = tab_bg.A, bg = bg })
    vim.api.nvim_set_hl(0, "NvimTreeCursorLine", { bg = tab_bg.A })
    vim.api.nvim_set_hl(0, "NvimTreeOpenedHL", { fg = fg, bold = true })
    vim.api.nvim_set_hl(0, "NvimTreeGitIgnoredIcon", { fg = dim })
    vim.api.nvim_set_hl(0, "NvimTreeExecFile", { link = "NvimTreeNormal" })
    vim.api.nvim_set_hl(0, "NvimTreeImageFile", { link = "NvimTreeNormal" })
end

local function icon_hl(group, s)
    local key = "TabsIcon" .. s .. group
    if not icon_hls[key] then
        icon_hls[key] = true
        vim.api.nvim_set_hl(0, key, { fg = get(group, "fg"), bg = tab_bg[s] })
    end
    return key
end

local function name(b)
    local n = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(b), ":t")
    return n ~= "" and n or "[No Name]"
end

function M.list()
    return vim.tbl_filter(function(b) return vim.bo[b].buflisted end, vim.api.nvim_list_bufs())
end

function M.render()
    local win = vim.api.nvim_get_current_win()
    local cur = vim.api.nvim_get_current_buf()
    if tostring(win) ~= vim.g.actual_curwin then
        return "%#TabsFill# " .. name(cur):gsub("%%", "%%%%") .. (vim.bo[cur].modified and modified or "")
    end
    local ok, devicons = pcall(require, "nvim-web-devicons")
    local texts, widths, active = {}, {}, 1
    for i, b in ipairs(M.list()) do
        local s = b == cur and "A" or "I"
        if s == "A" then active = i end
        local n = name(b)
        local icon, group = "", "Normal"
        if ok then icon, group = devicons.get_icon(n, vim.fn.fnamemodify(n, ":e"), { default = true }) end
        local mod = vim.bo[b].modified and modified or ""
        widths[i] = vim.api.nvim_strwidth(string.format("%s  %d %s %s%s  %s  %s", slant_l, i, icon, n, mod, close_icon, slant_r))
        texts[i] = table.concat({
            "%", b, "@v:lua.Tabs.click@%#TabsEdge", s, "#", slant_l, "%#Tabs", s, "#  ", i, " %#", icon_hl(group, s), "#", icon,
            "%#Tabs", s, "# ", (n:gsub("%%", "%%%%")), mod, "  %T%", b, "@v:lua.Tabs.close_click@", close_icon,
            "%T%#Tabs", s, "#  %#TabsEdge", s, "#", slant_r,
        })
    end
    local width, first, last, used = vim.api.nvim_win_get_width(win), active, active - 1, 0
    repeat
        local grew = false
        if widths[last + 1] and used + widths[last + 1] <= width then
            last, used, grew = last + 1, used + widths[last + 1], true
        end
        if widths[first - 1] and used + widths[first - 1] <= width then
            first, used, grew = first - 1, used + widths[first - 1], true
        end
    until not grew
    last = math.max(last, math.min(active, #texts))
    return "%#TabsFill#" .. table.concat(texts, "", first, last)
end

function M.close(buf)
    buf = buf or vim.api.nvim_get_current_buf()
    if vim.bo[buf].modified then
        return vim.notify("No write since last change", vim.log.levels.WARN)
    end
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.api.nvim_win_call(win, function()
            vim.cmd.bprevious()
            if vim.api.nvim_get_current_buf() == buf then vim.cmd.enew() end
        end)
    end
    vim.cmd.bdelete({ args = { buf }, bang = vim.bo[buf].buftype == "terminal" })
end

function M.jump(i)
    local b = M.list()[i]
    if b then vim.api.nvim_set_current_buf(b) end
end

function M.click(b) vim.api.nvim_set_current_buf(b) end

function M.close_click(b) M.close(b) end

local function attach()
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_config(win).relative == "" then
            local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
            local want = titles[ft] or (disabled[ft] and "" or expr)
            if vim.wo[win].winbar ~= want then vim.wo[win].winbar = want end
        end
    end
end

function M.setup()
    _G.Tabs = M
    set_hls()
    local group = vim.api.nvim_create_augroup("Tabs", {})
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = function() vim.schedule(set_hls) end })
    vim.api.nvim_create_autocmd({ "BufWinEnter", "WinNew", "WinEnter", "FileType", "TabEnter" }, { group = group, callback = attach })
    attach()
end

return M
