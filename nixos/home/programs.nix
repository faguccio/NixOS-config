{
  pkgs,
  lib,
  ...
}: let
  neovim = pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
    viAlias = true;
    vimAlias = true;
    withNodeJs = true;
    # Load the declarative init.lua below from $XDG_CONFIG_HOME/nvim.
    wrapRc = false;
    plugins = with pkgs.vimPlugins;
      map (plugin: {inherit plugin;}) [
        tokyonight-nvim
        nvim-web-devicons
        lualine-nvim
        which-key-nvim
        telescope-nvim
        telescope-fzf-native-nvim
        plenary-nvim
        nvim-tree-lua
        (nvim-treesitter.withPlugins (parsers:
          with parsers; [
            bash
            c
            cpp
            javascript
            json
            lua
            markdown
            markdown_inline
            nix
            python
            rust
            typescript
            vim
            vimdoc
            yaml
          ]))
        nvim-lspconfig
        nvim-cmp
        cmp-nvim-lsp
        luasnip
        cmp_luasnip
        friendly-snippets
        conform-nvim
        gitsigns-nvim
        nvim-autopairs
        nvim-surround
        comment-nvim
      ];
    wrapperArgs = [
      "--suffix"
      "PATH"
      ":"
      (lib.makeBinPath (with pkgs; [
        nil
        nixd
        lua-language-server
        pyright
        rust-analyzer
        typescript-language-server
        bash-language-server
        vscode-langservers-extracted
        yaml-language-server
        clang-tools
        nixfmt
        stylua
        black
        ripgrep
        fd
      ]))
    ];
  };
in {
  home-manager.users.f4g4 = {
    home.packages = with pkgs; [
      gnupg
      neovim
    ];

    nixpkgs.config.allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) [
        # Add additional package names here
        "vscode"
      ];

    programs.vscode = {
      enable = true;
      # Apply the override to the base vscode package, THEN use fhsWithPackages
      package = (pkgs.vscode.override {useVSCodeRipgrep = true;})
    .fhsWithPackages (ps: with ps; [rustup zlib openssl.dev pkg-config]);
    };

    programs.helix = {
      enable = true;
      settings = {
        theme = "autumn_night_transparent";
        editor.cursor-shape = {
          normal = "block";
          insert = "bar";
          select = "underline";
        };
      };
      languages.language = [
        {
          name = "nix";
          auto-format = true;
          formatter.command = "${pkgs.nixfmt}/bin/nixfmt";
        }
      ];
      themes = {
        autumn_night_transparent = {
          "inherits" = "autumn_night";
          "ui.background" = {};
        };
      };
    };

    # This Home Manager release is older than the Nixpkgs Neovim module, so
    # wrap Neovim directly and keep its user configuration declarative.
    home.sessionVariables.EDITOR = "nvim";
    home.shellAliases = {
      vi = "nvim";
      vim = "nvim";
    };

    xdg.configFile."nvim/init.lua".text = ''
      vim.g.mapleader = " "
      vim.g.maplocalleader = " "

      local opt = vim.opt
      opt.number = true
      opt.relativenumber = true
      opt.mouse = "a"
      opt.clipboard = "unnamedplus"
      opt.ignorecase = true
      opt.smartcase = true
      opt.signcolumn = "yes"
      opt.termguicolors = true
      opt.updatetime = 250
      opt.timeoutlen = 300
      opt.splitright = true
      opt.splitbelow = true
      opt.undofile = true
      opt.completeopt = { "menu", "menuone", "noselect" }

      vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
      vim.keymap.set("n", "<leader>w", "<cmd>write<CR>", { desc = "Save" })
      vim.keymap.set("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit" })

      require("tokyonight").setup({ style = "storm", transparent = false })
      vim.cmd.colorscheme("tokyonight")
      require("lualine").setup({ options = { theme = "tokyonight", globalstatus = true } })
      require("which-key").setup()
      require("gitsigns").setup()
      vim.keymap.set("n", "<leader>gd", "<cmd>Gitsigns diffthis<CR>", { desc = "Git diff (unstaged)" })
      vim.keymap.set("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<CR>", { desc = "Preview Git hunk" })
      vim.keymap.set("n", "<leader>gs", "<cmd>Telescope git_status<CR>", { desc = "Git status" })
      require("nvim-autopairs").setup()
      require("nvim-surround").setup()
      require("Comment").setup()

      require("telescope").setup({
        defaults = { layout_strategy = "horizontal", sorting_strategy = "ascending" },
      })
      pcall(require("telescope").load_extension, "fzf")
      vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>", { desc = "Find files" })
      vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Search text" })
      vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Find buffers" })
      vim.keymap.set("n", "<leader>fr", "<cmd>Telescope oldfiles<CR>", { desc = "Recent files" })
      vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Search help" })

      require("nvim-tree").setup({
        view = { width = 35 },
        renderer = { group_empty = true },
      })
      vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "File explorer" })

      -- Start Tree-sitter highlighting whenever a bundled parser is available.
      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })

      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      for _, server in ipairs({
        "nil_ls", "nixd", "lua_ls", "pyright", "rust_analyzer", "ts_ls",
        "bashls", "jsonls", "yamlls", "clangd",
      }) do
        vim.lsp.config(server, { capabilities = capabilities })
        vim.lsp.enable(server)
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set("n", keys, func, { buffer = event.buf, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("gr", vim.lsp.buf.references, "References")
          map("gi", vim.lsp.buf.implementation, "Go to implementation")
          map("K", vim.lsp.buf.hover, "Hover documentation")
          map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
        end,
      })
      vim.diagnostic.config({ severity_sort = true, float = { border = "rounded" } })
      vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line diagnostics" })
      vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Previous diagnostic" })
      vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Next diagnostic" })

      local cmp = require("cmp")
      local luasnip = require("luasnip")
      require("luasnip.loaders.from_vscode").lazy_load()
      cmp.setup({
        snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
        sources = cmp.config.sources({ { name = "nvim_lsp" }, { name = "luasnip" } }),
      })

      require("conform").setup({
        formatters_by_ft = {
          nix = { "nixfmt" },
          lua = { "stylua" },
          python = { "black" },
        },
      })
      vim.keymap.set("n", "<leader>f", function()
        require("conform").format({ lsp_format = "fallback", async = true })
      end, { desc = "Format buffer" })
    '';

    programs.git = {
      enable = true;
      userName = "Fabio Gaiba";
      userEmail = "faga2703@gmail.com";
      lfs.enable = true;
    };

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    # Nerd Font glyphs keep icons in terminal tools (e.g. nvim-tree) intact.
    xdg.configFile."ghostty/config".text = ''
      font-family = JetBrainsMono Nerd Font
      font-size = 15
      theme = TokyoNight
    '';

    programs.alacritty = {
      enable = true;
      theme = "tokyo_night";
      settings.font = {
        normal.family = "JetBrainsMono Nerd Font";
        size = 15.0;
      };
    };

    programs.foot = {
      enable = true;

      settings = {
        main = {
          font = "IBM Plex Mono:size=16";
          term = "foot";
          # box-drawings-uses-font-glyphs = "no";
          # dpi-aware = "no";
        };

        mouse = {
          alternate-scroll-mode = "yes";
        };

        colors-dark = {
          alpha = 1.0;

          background = "282828";
          foreground = "ebdbb2";
          regular0 = "282828";
          regular1 = "cc241d";
          regular2 = "98971a";
          regular3 = "d79921";
          regular4 = "458588";
          regular5 = "b16286";
          regular6 = "689d6a";
          regular7 = "a89984";
          bright0 = "928374";
          bright1 = "fb4934";
          bright2 = "b8bb26";
          bright3 = "fabd2f";
          bright4 = "83a598";
          bright5 = "d3869b";
          bright6 = "8ec07c";
          bright7 = "ebdbb2";
        };
      };
    };

    services.gammastep = {
      enable = true;
      provider = "manual";
      latitude = 48.12;
      longitude = 11.6;
    };
  };
}
