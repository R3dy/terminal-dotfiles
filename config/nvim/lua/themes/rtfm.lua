-- RTFM — Red Team Field Manual
-- Custom NvChad theme matching the RTFM ServiceNow app UI
-- Palette: deep navy bg, red + blue accents, cool gray text

local M = {}

M.base_30 = {
  white = "#c9d1d9",
  darker_black = "#060a14",
  black = "#0a0e1a", -- nvim bg
  black2 = "#0f1525",
  one_bg = "#141b2d",
  one_bg2 = "#1c2333",
  one_bg3 = "#232b3e",
  grey = "#2d3a5c",
  grey_fg = "#3d4a6a",
  grey_fg2 = "#4d5a7a",
  light_grey = "#64748b",
  red = "#e53e3e",
  baby_pink = "#f87171",
  pink = "#fb7185",
  line = "#1c2333",
  green = "#22c55e",
  vibrant_green = "#4ade80",
  blue = "#3b82f6",
  nord_blue = "#60a5fa",
  yellow = "#f59e0b",
  sun = "#fbbf24",
  purple = "#a855f7",
  dark_purple = "#7c3aed",
  teal = "#06b6d4",
  orange = "#f97316",
  cyan = "#22d3ee",
  statusline_bg = "#0f1525",
  lightbg = "#1c2333",
  pmenu_bg = "#3b82f6",
  folder_bg = "#60a5fa",
}

M.base_16 = {
  -- base00 to base07: background shades → foreground shades
  base00 = "#0a0e1a", -- bg
  base01 = "#0f1525", -- lighter bg (status bars)
  base02 = "#1c2333", -- selection bg
  base03 = "#2d3a5c", -- comments, line numbers
  base04 = "#64748b", -- dark fg (status bars)
  base05 = "#c9d1d9", -- default fg
  base06 = "#e2e8f0", -- light fg
  base07 = "#f0f4f8", -- lightest fg

  -- base08 to base0F: accent colors — RED DOMINANT
  base08 = "#e53e3e", -- variables — RED
  base09 = "#f87171", -- integers, constants — light red
  base0A = "#f59e0b", -- classes, search — amber
  base0B = "#94a3b8", -- strings — cool gray (readable, not competing)
  base0C = "#60a5fa", -- regex, escape chars — blue
  base0D = "#3b82f6", -- functions, headings — blue
  base0E = "#e53e3e", -- keywords, tags — RED
  base0F = "#c53030", -- deprecated, embedded — dark red
}

M.polish_hl = {
  treesitter = {
    ["@variable"] = { fg = M.base_30.white },
    ["@variable.parameter"] = { fg = M.base_30.nord_blue },
    ["@function"] = { fg = M.base_16.base0D },
    ["@function.call"] = { fg = M.base_30.nord_blue },
    ["@keyword"] = { fg = M.base_30.red, bold = true },
    ["@keyword.return"] = { fg = M.base_30.red, bold = true },
    ["@keyword.conditional"] = { fg = M.base_30.red, bold = true },
    ["@keyword.repeat"] = { fg = M.base_30.red, bold = true },
    ["@keyword.import"] = { fg = M.base_30.red },
    ["@string"] = { fg = "#94a3b8" },
    ["@type"] = { fg = M.base_30.yellow },
    ["@type.builtin"] = { fg = M.base_30.teal },
    ["@constructor"] = { fg = M.base_30.yellow },
    ["@tag"] = { fg = M.base_30.red },
    ["@tag.delimiter"] = { fg = M.base_30.grey_fg2 },
    ["@tag.attribute"] = { fg = M.base_30.nord_blue },
    ["@operator"] = { fg = M.base_30.red },
    ["@punctuation.bracket"] = { fg = M.base_30.light_grey },
    ["@punctuation.delimiter"] = { fg = M.base_30.light_grey },
    ["@constant"] = { fg = M.base_30.baby_pink },
    ["@constant.builtin"] = { fg = M.base_30.baby_pink },
    ["@number"] = { fg = M.base_30.baby_pink },
    ["@boolean"] = { fg = M.base_30.red },
    ["@comment"] = { fg = M.base_30.grey_fg2, italic = true },
    ["@property"] = { fg = M.base_30.teal },
    ["@field"] = { fg = M.base_30.teal },
    ["@markup.heading"] = { fg = M.base_30.red, bold = true },
    ["@markup.link"] = { fg = M.base_30.nord_blue },
    ["@markup.strong"] = { fg = M.base_30.white, bold = true },
    ["@markup.italic"] = { fg = M.base_30.white, italic = true },
    ["@markup.raw"] = { fg = M.base_30.light_grey },
  },

  syntax = {
    Comment = { fg = M.base_30.grey_fg2, italic = true },
    String = { fg = "#94a3b8" },
    Function = { fg = M.base_16.base0D },
    Keyword = { fg = M.base_30.red, bold = true },
    Type = { fg = M.base_30.yellow },
    Operator = { fg = M.base_30.red },
    Number = { fg = M.base_30.baby_pink },
    Constant = { fg = M.base_30.baby_pink },
    Tag = { fg = M.base_30.red },
  },
}

M.type = "dark"

M = require("base46").override_theme(M, "rtfm")

return M
