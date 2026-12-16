return {
    "sindrets/diffview.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons" },
    cmd = {
        "DiffviewOpen",
        "DiffviewClose",
        "DiffviewToggleFiles",
        "DiffviewFocusFiles",
        "DiffviewRefresh",
        "DiffviewFileHistory",
    },
    keys = {
        {
            "<leader>gd",
            function()
                if require("diffview.lib").get_current_view() then
                    vim.cmd("DiffviewClose")
                else
                    vim.cmd("DiffviewOpen")
                end
            end,
            desc = "Diffview: toggle working tree",
        },
        { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>",         desc = "Diffview: current file history" },
        { "<leader>gH", "<cmd>DiffviewFileHistory<cr>",           desc = "Diffview: repo history" },
        { "<leader>gq", "<cmd>DiffviewClose<cr>",                 desc = "Diffview: close" },
    },
    opts = {
        enhanced_diff_hl = true,
        view = {
            merge_tool = { layout = "diff3_mixed" },
        },
    },
}
