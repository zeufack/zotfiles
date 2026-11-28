-- nvim-treesitter `main` branch (the rewrite for nvim 0.12+). It only installs
-- parsers and queries: highlighting comes from nvim itself (vim.treesitter.start)
-- and indentation is opt-in, so both are switched on per buffer below.
-- Needs the tree-sitter CLI and a C compiler to build parsers.
local ts = require("nvim-treesitter")

local ensure_installed = {
    "go", "lua", "vim", "vimdoc", "query", "python", "zig", "bash", "fish",
    -- TS / React / Next.js stack
    "javascript", "typescript", "tsx", "jsdoc",
    "html", "css", "scss", "json", "json5", "markdown", "markdown_inline",
    -- DevOps
    "dockerfile", "yaml", "toml",
}

-- Async, and a no-op for parsers that are already installed
ts.install(ensure_installed)

local available = {}
for _, lang in ipairs(ts.get_available()) do
    available[lang] = true
end

local function attach(buf, lang)
    if not vim.api.nvim_buf_is_valid(buf) then return end
    -- Fails quietly when there's no parser yet (e.g. still being built)
    if not pcall(vim.treesitter.start, buf, lang) then return end
    if #vim.api.nvim_get_runtime_file("queries/" .. lang .. "/indents.scm", false) > 0 then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

local installing = {}

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("zot_treesitter", { clear = true }),
    desc = "Treesitter highlighting and indent; install missing parsers",
    callback = function(args)
        local buf = args.buf
        local lang = vim.treesitter.language.get_lang(args.match) or args.match
        if vim.treesitter.language.add(lang) then
            attach(buf, lang)
        elseif available[lang] and not installing[lang] then
            -- Like the old auto_install: build the parser, then attach
            installing[lang] = true
            ts.install(lang):await(vim.schedule_wrap(function()
                installing[lang] = nil
                attach(buf, lang)
            end))
        end
    end,
})

require("nvim-ts-autotag").setup({
    opts = {
        enable_close = true,
        enable_rename = true,
        enable_close_on_slash = true,
    },
})
