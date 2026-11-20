return {
    "barrett-ruth/live-server.nvim",
    build = "pnpm add -g live-server",
    cmd = { "LiveServerStart", "LiveServerStop", "LiveServerToggle" },
    keys = {
        { "<leader>lt", "<cmd>LiveServerToggle<cr>", desc = "Live Server Toggle" },
    },
    init = function()
        -- vim.g.live_server must be set BEFORE the plugin loads
        vim.g.live_server = {
            port = 5555,
        }
    end,
}
