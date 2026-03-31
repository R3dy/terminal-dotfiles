-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
	theme = "rtfm",

	hl_override = {
		Comment = { italic = true },
		["@comment"] = { italic = true },
		-- RTFM palette overrides
		CursorLine = { bg = "#111827" },
		CursorLineNr = { fg = "#e53e3e", bold = true },
		LineNr = { fg = "#2d3a5c" },
		Visual = { bg = "#1a2340" },
		Search = { fg = "#060a14", bg = "#f59e0b" },
		IncSearch = { fg = "#060a14", bg = "#e53e3e" },
	},

	hl_add = {
		-- RTFM design system colors
		RedcellRed = { fg = "#e53e3e" },
		RedcellGreen = { fg = "#22c55e" },
		RedcellBlue = { fg = "#3b82f6" },
		RedcellAmber = { fg = "#f59e0b" },
	},
}

M.ui = {
	statusline = {
		theme = "vscode_colored",
	},

	tabufline = {
		lazyload = false,
	},
}

M.nvdash = {
	load_on_startup = true,

	header = {
		"                                                        ",
		"  ╔══════════════════════════════════════════════════╗   ",
		"  ║                                                  ║   ",
		"  ║   ██████  ████████ ███████ ███    ███            ║   ",
		"  ║   ██   ██    ██    ██      ████  ████            ║   ",
		"  ║   ██████     ██    █████   ██ ████ ██            ║   ",
		"  ║   ██   ██    ██    ██      ██  ██  ██            ║   ",
		"  ║   ██   ██    ██    ██      ██      ██            ║   ",
		"  ║                                                  ║   ",
		"  ║   // RED TEAM FIELD MANUAL                       ║   ",
		"  ║                                                  ║   ",
		"  ╚══════════════════════════════════════════════════╝   ",
		"                                                        ",
	},

	buttons = {
		{ txt = "  Find File", keys = "ff", cmd = "Telescope find_files" },
		{ txt = "  Recent Files", keys = "fo", cmd = "Telescope oldfiles" },
		{ txt = "󰈭  Find Word", keys = "fw", cmd = "Telescope live_grep" },
		{ txt = "  Bookmarks", keys = "bm", cmd = "Telescope marks" },
		{ txt = "  Themes", keys = "th", cmd = "Telescope themes" },
		{ txt = "  Mappings", keys = "ch", cmd = "NvCheatsheet" },

		{ txt = "─", hl = "NvDashLazy", no_gap = true, rep = true },

		{
			txt = function()
				local stats = require("lazy").stats()
				local ms = math.floor(stats.startuptime) .. " ms"
				return "  Loaded " .. stats.loaded .. "/" .. stats.count .. " plugins in " .. ms
			end,
			hl = "NvDashLazy",
			no_gap = true,
		},

		{ txt = "─", hl = "NvDashLazy", no_gap = true, rep = true },
	},
}

return M
