-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are required (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Disable unused remote plugin providers.
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

-- [[ Install `lazy.nvim` plugin manager ]]
--    https://github.com/folke/lazy.nvim
--    `:help lazy.nvim.txt` for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

-- [[ Configure plugins ]]
-- NOTE: Here is where you install your plugins.
--  You can configure plugins using the `config` key.
--
--  You can also configure plugins after the setup call,
--    as they will be available in your neovim runtime.
local fzf_picker_actions = {}
require('lazy').setup({
  -- NOTE: First, some plugins that don't require any configuration

  -- Git related plugins
  'tpope/vim-fugitive',

  -- Useful plugin to show you pending keybinds.
  { 'folke/which-key.nvim', opts = { spec = { { '<leader>f', group = 'fzf', mode = { 'n', 'v' } } } } },

  -- Adds git related signs to the gutter, as well as utilities for managing changes
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      -- See `:help gitsigns.txt`
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      on_attach = function(bufnr)
        vim.keymap.set('n', '<leader>gp', require('gitsigns').preview_hunk_inline, { buffer = bufnr, desc = 'Preview git hunk' })

        -- don't override the built-in and fugitive keymaps
        local gs = package.loaded.gitsigns

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        vim.keymap.set('n', 'K', function()
          if vim.wo.diff then
            return 'K'
          end
          vim.schedule(function()
            gs.next_hunk()
          end)
          return '<Ignore>'
        end, { expr = true, buffer = bufnr, desc = 'Jump to next hunk' })
        vim.keymap.set('n', 'I', function()
          if vim.wo.diff then
            return 'I'
          end
          vim.schedule(function()
            gs.prev_hunk()
          end)
          return '<Ignore>'
        end, { expr = true, buffer = bufnr, desc = 'Jump to previous hunk' })

        -- Actions
        vim.keymap.set('n', '<leader>gs', gs.stage_hunk, { desc = 'Stage hunk' })
        vim.keymap.set('n', '<leader>gr', gs.reset_hunk, { desc = 'Reset hunk' })
        vim.keymap.set('n', '<leader>gu', gs.undo_stage_hunk, { desc = 'Undo stage hunk' })
        vim.keymap.set('n', '<leader>gS', gs.stage_buffer, { desc = 'Stage buffer' })
        vim.keymap.set('n', '<leader>gR', gs.reset_buffer, { desc = 'Reset buffer' })
        vim.keymap.set('n', '<leader>gp', gs.preview_hunk, { desc = 'Preview hunk' })
        vim.keymap.set('n', '<leader>gb', gs.toggle_current_line_blame, { desc = 'Blame line' })

        -- Text object
        vim.keymap.set({'o', 'x'}, 'hh', ':<C-U>Gitsigns select_hunk<CR>', { desc = 'Select current change hunk' })

      end,
    },
  },

  {
    -- Themes
    'navarasu/onedark.nvim',
    priority = 1000,
    config = function()
      require('onedark').setup  {
        transparent = {
            lualine = true,
            background = true,
            tabline = true,
            statusline = true,
        },
        colors = {
          black = '#080808',
          bg0 = vim.env.COLOR_BG,
          bg1 = vim.env.COLOR_DIM_BG,
          bg2 = 'NONE',
          bg3 = '#585858',
          bg4 = '#6c6c6c',
        },
        highlights = {
          ["CursorLine"] = { bg = '#141414' },
          ["CursorLineNr"] = { fg = '$orange' },
          ["NvimTreeOpenedHL"] = { fg = '$green' },
        }
      }
      vim.cmd.colorscheme 'onedark'
    end,
  },

  {
    -- Set lualine as statusline
    'nvim-lualine/lualine.nvim',
    config = function()
      local custom_theme = require 'lualine.themes.onedark'
      custom_theme.command.a = {fg = '#ffffff', bg = vim.env.COLOR_DIM_YELLOW}
      custom_theme.insert.a = {fg = '#ffffff', bg = vim.env.COLOR_DIM_BLUE}
      custom_theme.visual.a = {fg = '#ffffff', bg = vim.env.COLOR_DIM_MAGENTA}
      custom_theme.normal.a = {fg = '#ffffff', bg = vim.env.COLOR_DIM_GREEN}
      custom_theme.terminal.a = {fg = '#ffffff', bg = vim.env.COLOR_DIM_CYAN}
      custom_theme.replace.a = {fg = '#ffffff', bg = vim.env.COLOR_RED}
			-- Override 'encoding': Don't display if encoding is UTF-8.
			encoding = function()
				local ret, _ = (vim.bo.fenc or vim.go.enc):gsub("^utf%-8$", "")
				return ret
			end
			-- fileformat: Don't display if &ff is unix.
			fileformat = function()
				local ret, _ = vim.bo.fileformat:gsub("^unix$", "")
				return ret
			end
      branchfmt = function(name, context)
        if #name < 20 then
          return name
        end
        name = string.gsub(name, '^.*/', '…/')
        if #name < 20 then
          return name
        end
        return string.sub(name, 1, 19) .. "…"
      end
      require('lualine').setup {
        options = {
          icons_enabled = true,
          theme = custom_theme,
          component_separators = '',
          section_separators = {left ='', right = ''},
          globalstatus = true,
        },
        sections = {
          lualine_a = {{ 'mode', separator = { left = '', right = '' }}},
          lualine_b = {{ 'filename', icons_enabled = true, path = 1, file_status = true, separator = { right = ''}}},
          lualine_c = {},
          lualine_x = {{'%B', padding = 0, fmt = function(s, c) return "0x" .. s end}, 'location'},
          lualine_y = {fileformat, encoding, 'filetype'},
          lualine_z = {{'branch', icon = '', color = {fg = '#ffffff', bg = vim.env.COLOR_DIM_CYAN}, fmt = branchfmt, separator = { left = '', right = '' }}},
        }
      }
    end,
  },

  -- "gc" to comment visual regions/lines
  { 'numToStr/Comment.nvim', opts = {} },

  {
    "ibhagwan/fzf-lua",
    -- optional for icon support
    dependencies = { "nvim-tree/nvim-web-devicons" },
    -- or if using mini.icons/mini.nvim
    -- dependencies = { "nvim-mini/mini.icons" },
    -- Register the UI picker after startup, before any picker is invoked.
    event = "VeryLazy",
    cmd = "FzfLua",
    keys = {
      { "<C-p>", function() fzf_picker_actions.find_buffers_and_files() end, mode = { "n", "v" }, desc = "Find buffers and files" },
      { "<C-t>", function() fzf_picker_actions.find_definitions() end, mode = { "n", "v" }, desc = "Project definitions (ctags)" },
      { "<C-g>", function() fzf_picker_actions.live_grep() end, mode = { "n", "v" }, desc = "Grep files" },
      { "<leader>ff", "<cmd>FzfLua files<cr>", mode = { "n", "v" }, desc = "Find files" },
      { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Find buffers" },
      { "<leader>fm", function() fzf_picker_actions.changed_files() end, mode = { "n", "v" }, desc = "Find changed files" },
      { "<leader>fg", function() fzf_picker_actions.live_grep() end, mode = { "n", "v" }, desc = "Grep files" },
      { "<leader>ft", function() fzf_picker_actions.find_definitions() end, mode = { "n", "v" }, desc = "Project definitions (ctags)" },
      { "<leader>fo", "<cmd>FzfLua jumps<cr>", desc = "Jump history" },
      { "<leader>fc", function() fzf_picker_actions.select_git_base() end, mode = { "n", "v" }, desc = "Change Gitsigns base" },
      { "<leader>fa", "<cmd>FzfLua lsp_code_actions<cr>", mode = { "n", "x" }, desc = "LSP code actions" },
      { "<leader>fi", "<cmd>FzfLua lsp_implementations<cr>", desc = "LSP implementations" },
      { "<leader>fr", "<cmd>FzfLua lsp_references<cr>", desc = "LSP references" },
      { "<leader>fy", "<cmd>FzfLua lsp_typedefs<cr>", desc = "LSP type definitions" },
      { "<leader>fO", function() fzf_picker_actions.document_symbols() end, mode = { "n", "v" }, desc = "LSP document symbols" },
      { "<leader>fw", "<cmd>FzfLua lsp_workspace_symbols<cr>", desc = "LSP workspace symbols" },
    },
    config = function()
      local fzf_lua = require "fzf-lua"
      local fzf_utils = require "fzf-lua.utils"

      local function current_selection()
        if fzf_utils.mode_is_visual() then
          return (fzf_utils.get_visual_selection())
        end
        if vim.fn.mode() == "n" and vim.v.hlsearch == 1 then
          return vim.fn.getreg("/"), true
        end
      end

      local function vim_search_to_regex(search)
        if not vim.o.magic and search:sub(1, 2) ~= [[\V]] then
          return nil
        end
        local escaped = {
          ["<"] = [[\b]], [">"] = [[\b]],
          ["+"] = "+", ["?"] = "?", ["="] = "?",
          ["|"] = "|", ["("] = "(", [")"] = ")",
          ["."] = [[\.]], ["*"] = [[\*]], ["["] = [[\[]],
          ["^"] = [[\^]], ["$"] = [[\$]], ["\\"] = [[\\]], ["/"] = "/",
        }
        local parts, i, very_nomagic, multiline = {}, 1, false, false
        while i <= #search do
          local char = search:sub(i, i)
          if char == "\\" then
            i = i + 1
            local next_char = search:sub(i, i)
            if next_char == "V" then
              very_nomagic = true
            elseif next_char == "m" then
              very_nomagic = false
            elseif next_char == "n" then
              parts[#parts + 1] = [[\n]]
              multiline = true
            else
              if very_nomagic and (next_char == "." or next_char == "*" or next_char == "["
                  or next_char == "^" or next_char == "$") then
                return nil
              end
              local replacement = escaped[next_char]
              if not replacement then return nil end
              parts[#parts + 1] = replacement
            end
          elseif very_nomagic then
            parts[#parts + 1] = fzf_utils.rg_escape(char)
          elseif char == "[" or char == "~"
              or char == "^" and i ~= 1
              or char == "$" and i ~= #search then
            return nil
          elseif char == "." or char == "*" or char == "^" or char == "$" then
            parts[#parts + 1] = char
          else
            parts[#parts + 1] = fzf_utils.rg_escape(char)
          end
          i = i + 1
        end
        return table.concat(parts), multiline
      end

      find_project_definitions = function(opts)
        if vim.fn.executable("ctags") == 0 then
          vim.notify("ctags executable not found", vim.log.levels.WARN)
          return
        end

        if vim.fn.executable("rg") == 0 then
          vim.notify("rg executable not found", vim.log.levels.WARN)
          return
        end

        opts = opts or {}
        local ctags_cmd = "rg --files --follow -g '*.py' | ctags -L - -f - --fields=+n --extra=+q --sort=no --python-kinds=+cfmv-i 2>/dev/null"

        return fzf_lua.tags(vim.tbl_deep_extend("force", {
          cwd = vim.uv.cwd(),
          cmd = ctags_cmd,
          ctags_autogen = true,
          -- previewer = "bat",
          file_icons = false,
          silent = true,
          actions = {
            ["ctrl-g"] = false,
          },
        }, opts))
      end

      fzf_lua.setup {
        actions = {
          files = {
            ["enter"] = fzf_lua.actions.file_edit,
          },
        },
        defaults = {
          git_icons = false,
          prompt = '❯ ',
          header_prefix = '',
          header_separator = ' ',
          actions = {
            ["ctrl-b"] = function(_, opts)
              fzf_lua.buffers({ query = opts.last_query })
            end,
            ["ctrl-f"] = function(_, opts)
              fzf_lua.files({ query = opts.last_query })
            end,
            ["ctrl-g"] = function(_, opts)
              fzf_lua.live_grep({ regex = opts.last_query })
            end,
            ["ctrl-t"] = function(_, opts)
              find_project_definitions({ query = opts.last_query })
            end,
          },
        },
        fzf_opts = {
          ['--layout'] = 'default',
          ['--header-first'] = true,
        },
        fzf_colors = {
          ["bg+"] = { "bg", "CursorLine" },
        },
        winopts = {
          treesitter = false,
          -- Disable the dimming backdrop shade to avoid an extra redraw pass.
          backdrop = 100,
          preview = {
            layout = "flex",
            flip_columns = 200,
            vertical = "up:66%",
            -- Native in-process previewer: no per-keystroke process fork (was "bat").
            default = "builtin",
            -- Debounce preview updates while scrolling fast (default ~20ms).
            delay = 100,
            winopts = { number = false },
          },
        },
        previewers = {
          builtin = {
            treesitter = {
              enabled = false,
            },
          },
        },
        buffers = {
          filename_only = false,
          ignore_current_buffer = true,
          actions = {
            ["enter"] = function(selected, opts)
              if #selected > 0 then
                return fzf_lua.actions.buf_edit(selected, opts)
              end
              -- Handle early Enter, but don't switch buffers after a failed search.
              if (opts.last_query or "") == "" then
                vim.cmd.bprevious()
              end
            end,
          },
          -- Strip the "[bufnr] <flags>" prefix so buffer rows visually match the
          -- files picker. Entry fields are separated by U+2002 (nbsp); the path is
          -- always the last field and the devicon the second-to-last, so:
          --   --with-nth=-2.. shows only "<icon> <path>" (hides bufnr/flags)
          --   --nth=-1..      restricts fuzzy matching to the path field
          fzf_opts = {
            ["--delimiter"] = "\u{2002}",
            ["--with-nth"] = "-2..",
            ["--nth"] = "-1..",
          },
          -- No preview for buffers; toggle on demand with the default preview key.
          winopts = { preview = { hidden = true } },
        },
        grep = {
          follow = true,
          no_esc = true,
          actions = {
            ["ctrl-g"] = false,
          },
          fzf_opts = {
            ["--disabled"] = true,
          },
        },
        tags = {
          follow = true,
          actions = {
            ["ctrl-g"] = false,
          },
        },
        lsp = {
          document_symbols = {
            locate = true,
            fzf_opts = {
              ['--layout'] = 'reverse-list',
            },
          },
          workspace_symbols = {
            actions = {
              ["ctrl-g"] = false,
            },
          },
        },
        files = {
          follow = true,
          cwd_prompt = false,
          -- formatter = "path.filename_first",
          -- No preview for files; toggle on demand with the default preview key.
          winopts = { preview = { hidden = true } },
        },
        keymap = {
          builtin = {
            ["<C-l>"] = "toggle-preview",
          },
          fzf = {
            ["ctrl-c"] = "abort",
            ["tab"] = "toggle+up",
            ["shift-tab"] = "toggle+down",
            ["ctrl-]"] = "toggle-all",
          },
        },
      }

      fzf_lua.register_ui_select()

      local function document_symbols_from_cursor()
        local bufnr = vim.api.nvim_get_current_buf()
        local winid = vim.api.nvim_get_current_win()
        local view = vim.fn.winsaveview()
        local results = vim.lsp.buf_request_sync(bufnr, "textDocument/documentSymbol", {
          textDocument = vim.lsp.util.make_text_document_params(bufnr),
        }, 1000)
        local line = 0
        for client_id, response in pairs(results or {}) do
          local encoding = vim.lsp.get_client_by_id(client_id).offset_encoding
          for _, item in ipairs(vim.lsp.util.symbols_to_items(response.result or {}, bufnr, encoding)) do
            if item.filename == vim.api.nvim_buf_get_name(bufnr) and item.lnum <= view.lnum then
              line = math.max(line, item.lnum)
            end
          end
        end
        if line == 0 then
          return fzf_lua.lsp_document_symbols()
        end

        -- Let locate capture the preceding symbol's line, then restore the buffer.
        vim.api.nvim_win_set_cursor(winid, { line, 0 })
        fzf_utils.clear_CTX()
        local ok, err = pcall(fzf_lua.lsp_document_symbols)
        vim.api.nvim_win_call(winid, function()
          vim.fn.winrestview(view)
        end)
        if not ok then
          error(err)
        end
      end
      local function select_git_base()
        local path = vim.bo.buftype == '' and vim.fn.expand('%:p') or ''
        local cwd = path ~= '' and vim.fn.fnamemodify(path, ':h') or vim.fn.getcwd()
        local result = vim.system({
          'git', '-C', cwd, 'log', '--color=always', '--format=%H %C(yellow)%h%C(reset) %C(cyan)%cs%C(reset) %s %C(yellow)%d%C(reset)',
        }):wait()
        if result.code ~= 0 then
          vim.notify('Cannot list base commits: ' .. vim.trim(result.stderr or ''), vim.log.levels.WARN)
          return
        end

        local entries = { 'INDEX ' .. fzf_utils.ansi_codes.green('Reset to Git index (default)') }
        vim.list_extend(entries, vim.split(result.stdout, '\n', { trimempty = true }))
        fzf_lua.fzf_exec(entries, {
          previewer = false,
          fzf_opts = {
            ['--ansi'] = true,
            ['--with-nth'] = '2..',
            ['--no-sort'] = true,
            ['--no-multi'] = true,
          },
          actions = {
            ['enter'] = function(selected)
              if not selected or not selected[1] then
                return
              end
              local base = selected[1]:match('^(%S+)')
              if base == 'INDEX' then
                require('gitsigns').reset_base(true)
              else
                require('gitsigns').change_base(base, true)
              end
            end,
          },
          winopts = {
            title = " Gitsigns change_base ",
            title_pos = "center",
            preview = { hidden = true },
          },
        })
      end
      local function changed_files()
        local ok, gitsigns_config = pcall(require, 'gitsigns.config')
        local base = ok and gitsigns_config.config.base or nil
        if not base or base == ':0' then
          base = 'HEAD'
        end
        local base_arg = vim.fn.shellescape(base)
        local git_diff_previewer = vim.tbl_deep_extend("force", {},
          require("fzf-lua.config").globals.previewers.git_diff,
          {
            cmd_deleted = "git diff --color " .. base_arg .. " --",
            cmd_modified = "git diff --color " .. base_arg,
          })
        fzf_lua.git_files({
          cmd = "{ git -c core.quotepath=false diff --name-status --diff-filter=d --no-renames "
            .. base_arg .. " -- | sed 's/^\\([A-Z]\\)\t/ \\1 /' | sort -u"
            .. "; git -c core.quotepath=false ls-files --others --exclude-standard"
            .. " | sed 's/^/?? /' | sort -u; }",
          fn_transform = [[return require("fzf-lua.make_entry").git_status]],
          fzf_opts = { ["--no-sort"] = true },
          previewer = git_diff_previewer,
          winopts = {
            title = " Changed files vs " .. base .. " ",
            title_pos = "center",
            preview = { hidden = false },
          },
        })
      end
      local function find_buffers_and_files()
        fzf_lua.combine({
          pickers = "buffers;files",
          winopts = {
            title = " Buffers and files ",
            title_pos = "center",
            preview = { hidden = true },
          },
        })
      end
      local function find_definitions()
        local selection = current_selection()
        find_project_definitions({
          query = selection,
          fzf_opts = selection and selection ~= "" and { ["--no-extended"] = true } or nil,
        })
      end
      local function live_grep()
        local selection, is_search = current_selection()
        if is_search and selection ~= "" then
          local regex, multiline = vim_search_to_regex(selection)
          if not regex or multiline and vim.fn.executable("rg") == 0 then
            vim.notify("Cannot translate the current Vim search to a ripgrep regex", vim.log.levels.WARN)
            regex = nil
          end
          fzf_lua.live_grep({
            regex = regex,
            rg_glob = false,
            rg_opts = regex and multiline and "--multiline " .. require("fzf-lua.config").globals.grep.rg_opts or nil,
          })
          return
        end
        local opts = { regex = selection }
        if selection and selection ~= "" then
          opts.rg_opts = "--fixed-strings " .. require("fzf-lua.config").globals.grep.rg_opts
          opts.grep_opts = "--fixed-strings --binary-files=without-match --line-number --recursive --color=always -e"
          --  opts.rg_glob = false
        end
        fzf_lua.live_grep(opts)
      end
      fzf_picker_actions.find_buffers_and_files = find_buffers_and_files
      fzf_picker_actions.find_definitions = find_definitions
      fzf_picker_actions.live_grep = live_grep
      fzf_picker_actions.changed_files = changed_files
      fzf_picker_actions.select_git_base = select_git_base
      fzf_picker_actions.document_symbols = document_symbols_from_cursor
    end,
  },

  -- {
  --   -- Highlight, edit, and navigate code
  --   'nvim-treesitter/nvim-treesitter',
  --   lazy = false,
  --   build = ':TSUpdate',
  -- },

  {
    'nvim-tree/nvim-tree.lua',
    -- Newer revisions require SessionWritePre, missing from this Neovim 0.13 dev build.
    commit = '7ff7040bf6c246671eb55cb1727de4fd9f92a106',
    dependencies = {
      'nvim-tree/nvim-web-devicons',
    },
  },

	{
			"kylechui/nvim-surround",
			version = "*", -- Use for stability; omit to use `main` branch for the latest features
			event = "VeryLazy",
			config = function()
					require("nvim-surround").setup({
            move_cursor = "sticky",
					})
			end
	},

  -- {
  --   "supermaven-inc/supermaven-nvim",
  --   config = function()
  --     require("supermaven-nvim").setup({
  --       keymaps = {
  --         accept_suggestion = "<Tab>",
  --         clear_suggestion = "<S-Tab>",
  --         accept_word = "<C-k>",
  --       },
  --       color = {
  --         suggestion_color = "#5f5f87",
  --         cterm = 60,
  --       },
  --     })
  --   end,
  -- },

  'Vimjas/vim-python-pep8-indent',
}, {})

-- [[ Setting options ]]
-- See `:help vim.o`
-- NOTE: You can change these options as you wish!

-- Set highlight on search
vim.o.hlsearch = true

-- Make line numbers default
vim.wo.number = true

-- Keep some lines around the cursor
vim.o.scrolloff = 10

-- Highlight current line
vim.o.cursorline = true

-- Enable mouse mode
vim.o.mouse = 'a'

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.o.clipboard = 'unnamedplus'

-- Enable break indent
vim.o.breakindent = true

vim.o.smarttab = true
vim.o.softtabstop = 0
vim.api.nvim_create_autocmd('FileType', {
  callback = function()
    vim.bo.softtabstop = 0
  end,
})

vim.opt.foldmethod = 'indent'
vim.opt.foldlevel = 99

-- Cleaner diffs
vim.opt.fillchars:append({ diff = " " })

-- Save undo history
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or capital in search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.wo.signcolumn = 'yes'

-- Decrease update time
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- Set completeopt to have a better completion experience
vim.o.completeopt = 'menuone,noselect'

-- NOTE: You should make sure your terminal supports this
vim.o.termguicolors = true

-- [[ Configure LSP ]]
vim.lsp.config('ty', {
  cmd = { '/home/pnystro4/.local/bin/ty', 'server' },
  filetypes = { 'python' },
  root_markers = { 'ty.toml', 'pyproject.toml', '.git' },
})
vim.lsp.enable('ty')

-- [[ Basic Keymaps ]]

-- Keymaps for better default experience
-- See `:help vim.keymap.set()`
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- Remap for dealing with word wrap
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- Highlight yanked text briefly.
vim.api.nvim_create_autocmd('TextYankPost', {
  group = yank_highlight_group,
  callback = function()
    vim.hl.on_yank({
      higroup = 'Search',
      timeout = 300,
    })
  end,
})

-- [[ Configure Treesitter ]]
-- See `:help nvim-treesitter`
-- local treesitter_parsers = {
--   'bash',
--   'c',
--   'cpp',
--   'go',
--   'javascript',
--   'lua',
--   'markdown',
--   'markdown_inline',
--   'python',
--   'rust',
--   'tsx',
--   'typescript',
--   'vim',
--   'vimdoc',
-- }
-- 
-- require('nvim-treesitter').setup {
--   install_dir = vim.fn.stdpath 'data' .. '/site',
-- }
-- 
-- vim.api.nvim_create_autocmd('FileType', {
--   callback = function(args)
--     local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
--     if lang and vim.tbl_contains(treesitter_parsers, lang) then
--       pcall(vim.treesitter.start, args.buf, lang)
--     end
--   end,
-- })

-- document existing key chains
--require('which-key').register {
--  ['<leader>c'] = { name = '[C]ode', _ = 'which_key_ignore' },
--  ['<leader>d'] = { name = '[D]ocument', _ = 'which_key_ignore' },
--  ['<leader>g'] = { name = '[G]it', _ = 'which_key_ignore' },
--  ['<leader>h'] = { name = 'More git', _ = 'which_key_ignore' },
--  ['<leader>r'] = { name = '[R]ename', _ = 'which_key_ignore' },
--  ['<leader>s'] = { name = '[S]earch', _ = 'which_key_ignore' },
--  ['<leader>w'] = { name = '[W]orkspace', _ = 'which_key_ignore' },
--}

-- configure nvim-tree

-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- set termguicolors to enable highlight groups
vim.opt.termguicolors = true

-- OR setup with some options
require("nvim-tree").setup({
  sort = {
    sorter = "case_sensitive",
  },
  view = {
    width = {min = 30, max = 90},
  },
  renderer = {
    group_empty = true,
    symlink_destination = false,
    highlight_opened_files = "name",
  },
  modified = {
    enable = false,
  },
  filters = {
    dotfiles = true,
    custom = {"__pycache__"},
  },
  hijack_cursor = true,
  update_focused_file = {
    enable = true,
  },
})

vim.api.nvim_create_autocmd("QuitPre", {
  group = vim.api.nvim_create_augroup("NvimTreeQuit", { clear = true }),
  callback = function()
    if vim.bo.filetype == "NvimTree" or vim.api.nvim_win_get_config(0).relative ~= "" then
      return
    end

    local tree_windows = {}
    local other_windows = 0
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "NvimTree" then
        table.insert(tree_windows, win)
      elseif vim.api.nvim_win_get_config(win).relative == "" then
        other_windows = other_windows + 1
      end
    end

    if other_windows == 1 then
      for _, win in ipairs(tree_windows) do
        vim.api.nvim_win_close(win, false)
      end
    end
  end,
})

vim.api.nvim_create_autocmd("WinClosed", {
  group = vim.api.nvim_create_augroup("NvimTreeBufferFocus", { clear = true }),
  callback = function(event)
    local win = tonumber(event.match)
    if win ~= vim.api.nvim_get_current_win()
      or vim.bo.filetype == "NvimTree"
      or vim.api.nvim_win_get_config(win).relative ~= "" then
      return
    end

    local deleted_buf = vim.api.nvim_win_get_buf(win)
    local alternate_buf = vim.fn.bufnr("#")
    local tab = vim.api.nvim_get_current_tabpage()

    -- WinClosed precedes BufDelete; wait until the buffer has been unlisted.
    vim.schedule(function()
      if (vim.api.nvim_buf_is_valid(deleted_buf) and vim.bo[deleted_buf].buflisted)
        or vim.api.nvim_get_current_tabpage() ~= tab
        or vim.bo.filetype ~= "NvimTree" then
        return
      end

      for _, editor_win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
        if vim.bo[vim.api.nvim_win_get_buf(editor_win)].filetype ~= "NvimTree"
          and vim.api.nvim_win_get_config(editor_win).relative == "" then
          vim.api.nvim_set_current_win(editor_win)
          return
        end
      end

      local function usable(buf)
        return buf ~= deleted_buf
          and vim.api.nvim_buf_is_valid(buf)
          and vim.bo[buf].buflisted
          and vim.bo[buf].filetype ~= "NvimTree"
      end

      local buf = alternate_buf
      if not usable(buf) then
        local buffers = vim.fn.getbufinfo({ buflisted = 1 })
        table.sort(buffers, function(a, b) return a.lastused > b.lastused end)
        buf = nil
        for _, info in ipairs(buffers) do
          if usable(info.bufnr) then
            buf = info.bufnr
            break
          end
        end
      end

      vim.api.nvim_open_win(buf or vim.api.nvim_create_buf(true, false), true, {
        split = "right",
        win = vim.api.nvim_get_current_win(),
      })
    end)
  end,
})

vim.keymap.set('n', '<leader>t', function()
  require("nvim-tree.api").tree.toggle({ focus = false })
end, { desc = 'Toggle nvim-tree' })

vim.api.nvim_command('source ~/.config/nvim/keybinds.vim')
vim.keymap.del('x', 'in')

-- Configure cursorline to only show when focused
vim.api.nvim_create_autocmd({ "WinEnter", "FocusGained" }, {
  callback = function()
    local ok, cl = pcall(vim.api.nvim_win_get_var, 0, "auto-cursorline")
    if ok and cl then
      vim.wo.cursorline = true
      vim.api.nvim_win_del_var(0, "auto-cursorline")
    end
  end,
})
vim.api.nvim_create_autocmd({ "WinLeave", "FocusLost" }, {
  callback = function()
    local cl = vim.wo.cursorline
    if cl then
      vim.api.nvim_win_set_var(0, "auto-cursorline", cl)
      vim.wo.cursorline = false
    end
  end,
})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
