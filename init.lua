-- Visuals
vim.cmd.colorscheme("skittles")
if vim.fn.has("win32") then
    vim.o.guifont = "Cascadia_Mono:h11:w0"
end
vim.opt.linespace = 0

local tag_groups = {
  ["@comment.error"]   = { "FIXME", "BUG", "XXX", "ERROR" },
  ["@comment.warning"] = { "HACK", "WARNING", "WARN", "DEPRECATED", "CAUTION" },
  ["@comment.todo"]    = { "TODO", "TBD", "TASK", "IMPROVE" },
  ["@comment.note"]    = { "NOTE", "INFO", "REVIEW", "IDEA", "OPTIMIZE", "PERF", "QUESTION" },
}

local function add_todo_matches()
    for group, tags in pairs(tag_groups) do
        for _, tag in ipairs(tags) do
            pcall(vim.fn.matchadd, group,
                "\\(@\\=\\)" ..                -- Optional @ character in front of a tag
                "\\(\\<" .. tag .. "\\>\\)" .. -- The tag itself
                "\\s*\\((.*)\\)*" ..           -- Optional (author)
                "\\(:*\\)"                     -- Optional colon
            )
        end
    end
end

vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, { callback = add_todo_matches, })

add_todo_matches()

if vim.g.neovide then
     vim.g.neovide_position_animation_length = 0
     vim.g.neovide_cursor_animation_length = 0.00
     vim.g.neovide_cursor_trail_size = 0
     vim.g.neovide_cursor_animate_in_insert_mode = false
     vim.g.neovide_cursor_animate_command_line = false
     vim.g.neovide_scroll_animation_far_lines = 0
     vim.g.neovide_scroll_animation_length = 0.00
end

-- Enable custom per directory configs
vim.opt.exrc = true

-- Set showing current and relative line numbers
vim.opt.number         = true
vim.opt.relativenumber = true

-- Show hidden characters
vim.opt.listchars = {
    eol = "$",
    tab = "→ ",
    space = "·",
    extends = ">",
    precedes = "<",
    trail = "▫"
}
vim.opt.showbreak = "↲"

-- Change the way buffer switching works
vim.opt.switchbuf = { "uselast" }

-- Set maximum line length
-- vim.opt.textwidth   = 100
vim.opt.colorcolumn = ""

-- Set locale to english UTF-8
vim.cmd.language("en_US.UTF-8")

-- Add a russian keymap and disable it by default
vim.opt.keymap = "russian-jcukenwin"
vim.opt.iminsert = 0

-- Set nvim internal encoding
vim.opt.encoding = "utf-8"
if vim.fn.has("win32") then
    -- Use cp1251 (Windows Cyrillic) if not utf-8 when opening files
    vim.opt.fileencodings:remove({ "latin1", "default" })
    vim.opt.fileencodings:append({ "cp1251", })
end

-- Turn off annoying bell sound
vim.opt.belloff = "all"

--- Set tab options
-- Make \t appear as 8 spaces
vim.opt.tabstop     = 8
-- Allways indent by 4 when using tab. Every 8 spaces tab may potentially be used
vim.opt.softtabstop = 4
-- For > operator. Specifies amount of spaces added
vim.opt.shiftwidth  = 4
-- Always uses spaces even if tabs may be used.
vim.opt.expandtab   = true

-- Add working directory recursively
vim.opt.path = { '.', '', '**' }
vim.opt.grepprg = "rg --vimgrep --hidden --no-ignore-vcs"

-- Settings for C/C++
if vim.env.INCLUDE and vim.fn.has("win32") then
    -- Add include directory to path for easy go-to-file functionality
    local include_paths = vim.env.INCLUDE
    -- For some reason some paths have \\ in them. We need to replace them with single \
    include_paths = vim.fn.substitute(include_paths, "\\\\\\\\", "\\", "g") -- LMAO this \
    -- Replace \ with /
    include_paths = vim.fn.substitute(include_paths, "\\\\", "/", "g")
    -- Replace ; with ,
    include_paths = vim.fn.substitute(include_paths, ";", ",", "g")
    -- Replace <Space> with \\<Space>
    include_paths = vim.fn.substitute(include_paths, " ", "\\\\ ", "g")

    vim.opt.path:append(include_paths)
end

-- Set foldmethod
vim.opt.foldmethod = "syntax"
-- If supported by language server, fold using it
vim.api.nvim_create_autocmd( 'LspAttach', {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client:supports_method('textDocument/foldingRange') then
            vim.opt_local.foldmethod = "expr"
            vim.opt_local.foldexpr = 'v:lua.vim.lsp.foldexpr()'
        elseif vim.treesitter.get_parser(args.buf) then
            vim.opt_local.foldmethod = "expr"
            vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
        else
        end
    end,
})
-- Set completion options
vim.opt.completeopt = { "menu", "menuone", "popup", "noinsert", "fuzzy" }

-- Change default terminal shell
if vim.fn.has("win32") then
    vim.o.shell = "pwsh"
    vim.o.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command "
    vim.o.shellcmdflag = vim.o.shellcmdflag .. "$PSStyle.OutputRendering = 'PlainText';"
    vim.o.shellquote = ""
    vim.o.shellxquote = ""
end

-- nvim-tree configuration
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("nvim-tree").setup({
    disable_netrw = true,
    sort = {
        folders_first = true,
    },
    view = {
        side = "right",
    },
    renderer = {
        add_trailing = true,
        group_empty = true,
        indent_markers = {
            enable = true,
        },
        icons = {
            show = {
                file = false,
                folder = false,
                git  = false,
                modified = false,
                diagnostics = false,
                bookmarks = false,
                folder_arrow = false,
            },
            web_devicons = {
                file = { enable = false },
                folder = { enable = false},
            },
        },
    },
})

-- All custom mappings
require("mappings")

-- Status Line construction
require("statusline")

vim.cmd.packadd("nvim.undotree")


vim.lsp.enable("clangd")
-- vim.lsp.enable("csharp_ls")
vim.lsp.enable("omnisharp")

-- Tree sitter configuration
vim.treesitter.language.register("html", "html")
vim.treesitter.language.register("css", "css")
vim.treesitter.language.register("javascript", "javascript")
vim.treesitter.language.register("javascript", "javascriptreact")
vim.treesitter.language.register("typescript", "typescript")
vim.treesitter.language.register("tsx", "typescriptreact")
vim.treesitter.language.register("c_sharp", "cs")
vim.treesitter.language.register("cpp", "cpp")
vim.treesitter.language.register("c", "c")
vim.treesitter.language.register("python", "python")
vim.treesitter.language.register("python", "python2")
