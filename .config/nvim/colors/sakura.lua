-- Sakura: tema propio para Neovim
-- Paleta idéntica a .config/qtile/themes/sakura (gama burdeos/rosa de wallhaven-y8v9dk)
local p = {
  bg = "#4a1226",
  surface = "#5c1a33",
  selection = "#6e1f3d",
  fg = "#ffe4ee",
  moon = "#fff5f7",
  sakura = "#f5b8cb",
  pink = "#d4678f",
  pink_deep = "#e79ab5",
  muted = "#8a5a70",
  urgent = "#ff5f85",
  cream = "#f7d8a3",
  blue = "#9db8e8",
  cyan = "#b8dcea",
  green = "#9fd8a4",
}

local groups = {
  -- UI base
  Normal = { fg = p.fg, bg = p.bg },
  NormalFloat = { fg = p.fg, bg = p.surface },
  FloatBorder = { fg = p.pink, bg = p.surface },
  FloatTitle = { fg = p.sakura, bg = p.surface, bold = true },
  Cursor = { reverse = true },
  CursorLine = { bg = p.surface },
  CursorColumn = { bg = p.surface },
  CursorLineNr = { fg = p.sakura, bold = true },
  LineNr = { fg = p.muted },
  SignColumn = { fg = p.muted, bg = p.bg },
  ColorColumn = { bg = p.surface },
  Visual = { bg = p.selection },
  VisualNOS = { bg = p.selection },
  Search = { fg = p.bg, bg = p.pink },
  IncSearch = { fg = p.bg, bg = p.sakura },
  CurSearch = { fg = p.bg, bg = p.sakura },
  MatchParen = { fg = p.bg, bg = p.pink },
  NonText = { fg = p.muted },
  SpecialKey = { fg = p.muted },
  EndOfBuffer = { fg = p.bg },
  Whitespace = { fg = p.muted },
  Folded = { fg = p.muted, bg = p.surface },
  FoldColumn = { fg = p.muted, bg = p.bg },
  QuickFixLine = { bg = p.selection },
  WildMenu = { fg = p.bg, bg = p.sakura },
  Directory = { fg = p.blue },
  Question = { fg = p.cyan },
  MoreMsg = { fg = p.sakura },
  ModeMsg = { fg = p.sakura },
  Title = { fg = p.sakura, bold = true },
  MsgArea = { fg = p.fg, bg = p.bg },

  -- barras
  StatusLine = { fg = p.sakura, bg = p.surface, bold = true },
  StatusLineNC = { fg = p.muted, bg = p.surface },
  TabLine = { fg = p.muted, bg = p.bg },
  TabLineFill = { bg = p.bg },
  TabLineSel = { fg = p.fg, bg = p.surface, bold = true },
  WinSeparator = { fg = p.surface },
  VertSplit = { fg = p.surface },

  -- menu
  Pmenu = { fg = p.fg, bg = p.surface },
  PmenuSel = { fg = p.bg, bg = p.pink },
  PmenuSbar = { bg = p.surface },
  PmenuThumb = { bg = p.pink },

  -- sintaxis
  Comment = { fg = p.muted, italic = true },
  Constant = { fg = p.urgent },
  String = { fg = p.cream },
  Character = { fg = p.cream },
  Number = { fg = p.urgent },
  Boolean = { fg = p.urgent },
  Float = { fg = p.urgent },
  Identifier = { fg = p.fg },
  Function = { fg = p.sakura },
  Statement = { fg = p.pink_deep },
  Keyword = { fg = p.pink_deep },
  Conditional = { fg = p.pink_deep },
  Repeat = { fg = p.pink_deep },
  Operator = { fg = p.pink_deep },
  Label = { fg = p.pink_deep },
  PreProc = { fg = p.pink },
  Include = { fg = p.pink },
  Define = { fg = p.pink },
  Macro = { fg = p.pink },
  Type = { fg = p.blue },
  StorageClass = { fg = p.blue },
  Structure = { fg = p.blue },
  Typedef = { fg = p.blue },
  Special = { fg = p.cyan },
  SpecialChar = { fg = p.cyan },
  Tag = { fg = p.pink_deep },
  Delimiter = { fg = p.pink_deep },
  SpecialComment = { fg = p.cyan, italic = true },
  Underlined = { fg = p.pink, underline = true },
  Todo = { fg = p.bg, bg = p.cream, bold = true },
  Error = { fg = p.urgent, bold = true },
  ErrorMsg = { fg = p.urgent, bold = true },
  WarningMsg = { fg = p.cream },

  -- ortografía
  SpellBad = { undercurl = true, sp = p.urgent },
  SpellCap = { undercurl = true, sp = p.blue },
  SpellLocal = { undercurl = true, sp = p.cyan },
  SpellRare = { undercurl = true, sp = p.pink },

  -- diff
  DiffAdd = { fg = p.green, bg = p.surface },
  DiffChange = { fg = p.cream, bg = p.surface },
  DiffDelete = { fg = p.urgent, bg = p.surface },
  DiffText = { fg = p.fg, bg = p.selection, bold = true },
  Added = { fg = p.green },
  Changed = { fg = p.cream },
  Removed = { fg = p.urgent },

  -- diagnósticos
  DiagnosticError = { fg = p.urgent },
  DiagnosticWarn = { fg = p.cream },
  DiagnosticInfo = { fg = p.blue },
  DiagnosticHint = { fg = p.cyan },
  DiagnosticOk = { fg = p.green },
  DiagnosticVirtualTextError = { fg = p.urgent, bg = p.surface },
  DiagnosticVirtualTextWarn = { fg = p.cream, bg = p.surface },
  DiagnosticVirtualTextInfo = { fg = p.blue, bg = p.surface },
  DiagnosticVirtualTextHint = { fg = p.cyan, bg = p.surface },
  DiagnosticUnderlineError = { undercurl = true, sp = p.urgent },
  DiagnosticUnderlineWarn = { undercurl = true, sp = p.cream },
  DiagnosticUnderlineInfo = { undercurl = true, sp = p.blue },
  DiagnosticUnderlineHint = { undercurl = true, sp = p.cyan },

  -- gitsigns
  GitSignsAdd = { fg = p.green },
  GitSignsChange = { fg = p.cream },
  GitSignsDelete = { fg = p.urgent },

  -- treesitter / lsp (links a los grupos base)
  ["@variable"] = { link = "Identifier" },
  ["@variable.builtin"] = { fg = p.pink_deep },
  ["@variable.parameter"] = { link = "Identifier" },
  ["@variable.member"] = { link = "Identifier" },
  ["@property"] = { link = "Identifier" },
  ["@function"] = { link = "Function" },
  ["@function.builtin"] = { fg = p.cyan },
  ["@function.method"] = { link = "Function" },
  ["@method"] = { link = "Function" },
  ["@keyword"] = { link = "Keyword" },
  ["@keyword.function"] = { link = "Keyword" },
  ["@keyword.return"] = { link = "Keyword" },
  ["@operator"] = { link = "Operator" },
  ["@string"] = { link = "String" },
  ["@string.escape"] = { link = "SpecialChar" },
  ["@number"] = { link = "Number" },
  ["@boolean"] = { link = "Boolean" },
  ["@constant"] = { link = "Constant" },
  ["@constant.builtin"] = { fg = p.cyan },
  ["@type"] = { link = "Type" },
  ["@type.builtin"] = { fg = p.blue, italic = true },
  ["@constructor"] = { link = "Type" },
  ["@attribute"] = { link = "PreProc" },
  ["@comment"] = { link = "Comment" },
  ["@punctuation.delimiter"] = { link = "Delimiter" },
  ["@punctuation.bracket"] = { link = "Delimiter" },
  ["@module"] = { link = "Include" },
  ["@tag"] = { link = "Tag" },
  ["@tag.attribute"] = { link = "PreProc" },
  ["@lsp.type.parameter"] = { link = "Identifier" },
  ["@lsp.type.property"] = { link = "Identifier" },
  ["@lsp.type.variable"] = { link = "Identifier" },
  ["@lsp.mod.deprecated"] = { link = "Comment" },
}

for name, opts in pairs(groups) do
  vim.api.nvim_set_hl(0, name, opts)
end

-- misma paleta de 16 colores que kitty/themes/sakura.conf
vim.g.terminal_color_0 = "#4a1226"
vim.g.terminal_color_1 = "#ff5f85"
vim.g.terminal_color_2 = "#9fd8a4"
vim.g.terminal_color_3 = "#f7d8a3"
vim.g.terminal_color_4 = "#9db8e8"
vim.g.terminal_color_5 = "#f5b8cb"
vim.g.terminal_color_6 = "#b8dcea"
vim.g.terminal_color_7 = "#ffe4ee"
vim.g.terminal_color_8 = "#6e1f3d"
vim.g.terminal_color_9 = "#ff8fb1"
vim.g.terminal_color_10 = "#c2e9c6"
vim.g.terminal_color_11 = "#ffe7c2"
vim.g.terminal_color_12 = "#c3d4f5"
vim.g.terminal_color_13 = "#fff5f7"
vim.g.terminal_color_14 = "#dcf1f8"
vim.g.terminal_color_15 = "#fff5f7"

vim.g.colors_name = "sakura"
