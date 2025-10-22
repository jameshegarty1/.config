return {
  {
    'mfussenegger/nvim-dap',
    dependencies = {
      'leoluz/nvim-dap-go',
      'rcarriga/nvim-dap-ui',
      'theHamsta/nvim-dap-virtual-text',
      'nvim-neotest/nvim-nio',
      'williamboman/mason.nvim',
    },
    lazy = true,
    config = function()
      local dap = require 'dap'

      dap.configurations.go = {
        -- Project-specific custom configurations
        {
          name = 'Storygraph API',
          type = 'go',
          request = 'launch',
          program = '${workspaceFolder}/cmd/scraper/main.go',
          args = { '--key=b0327abb57e2261da8919d6d9cf2b559830b3531550a9da48e4bf9f617fbc3b2' },

          showLog = true,
        },
      }

      --breakdap.configurations.rust = {
      --  {
      --    name = 'OpenLib Parser',
      --    type = 'codelldb',
      --    request = 'launch',
      --       program = '${workspaceFolder}/target/debug/${workspaceFolderBasename}',
      --      cwd = '${workspaceFolder}',
      --     args = { '${workspaceFolder}/data/ol_dump_works_2025-09-30.txt', '${workspaceFolder}/appconfig' },
      --    stopOnEntry = false,
      --  },
      -- }

      local ui = require 'dapui'

      require('dapui').setup {
        layouts = {
          {
            elements = {
              -- You can adjust the order here to prioritize what you want to see
              { id = 'scopes', size = 0.33 }, -- Increased from default ~0.25
              { id = 'breakpoints', size = 0.15 },
              { id = 'stacks', size = 0.15 },
              { id = 'watches', size = 0.30 }, -- Increased for expressions
            },
            size = 0.40, -- Wider sidebar (increased from default ~0.3)
            position = 'left',
          },
          {
            elements = {
              { id = 'repl', size = 0.45 }, -- REPL at the bottom
              { id = 'console', size = 0.55 }, -- Console output
            },
            size = 0.3, -- Height of bottom panel
            position = 'bottom',
          },
        },
        controls = {
          element = 'repl',
          enabled = true,
          icons = {
            disconnect = '',
            pause = '',
            play = '',
            run_last = '',
            step_back = '',
            step_into = '',
            step_out = '',
            step_over = '',
            terminate = '',
          },
        },
      }

      require('nvim-dap-virtual-text').setup {
        enabled = true, -- enable this plugin (the default)
        enabled_commands = true, -- create commands DapVirtualTextEnable, DapVirtualTextDisable, DapVirtualTextToggle, (DapVirtualTextForceRefresh for refreshing when debug adapter did not notify its termination)
        highlight_changed_variables = true, -- highlight changed values with NvimDapVirtualTextChanged, else always NvimDapVirtualText
        highlight_new_as_changed = false, -- highlight new variables in the same way as changed variables (if highlight_changed_variables)
        show_stop_reason = true, -- show stop reason when stopped for exceptions
        commented = false, -- prefix virtual text with comment string
        only_first_definition = true, -- only show virtual text at first definition (if there are multiple)
        all_references = false, -- show virtual text on all all references of the variable (not only definitions)
        clear_on_continue = false, -- clear virtual text on "continue" (might cause flickering when stepping)
        --- A callback that determines how a variable is displayed or whether it should be omitted
        --- @param variable Variable https://microsoft.github.io/debug-adapter-protocol/specification#Types_Variable
        --- @param buf number
        --- @param stackframe dap.StackFrame https://microsoft.github.io/debug-adapter-protocol/specification#Types_StackFrame
        --- @param node userdata tree-sitter node identified as variable definition of reference (see `:h tsnode`)
        --- @param options nvim_dap_virtual_text_options Current options for nvim-dap-virtual-text
        --- @return string|nil A text how the virtual text should be displayed or nil, if this variable shouldn't be displayed
        display_callback = function(variable, buf, stackframe, node, options)
          -- by default, strip out new line characters
          if options.virt_text_pos == 'inline' then
            return ' = ' .. variable.value:gsub('%s+', ' ')
          else
            return variable.name .. ' = ' .. variable.value:gsub('%s+', ' ')
          end
        end,
        -- position of virtual text, see `:h nvim_buf_set_extmark()`, default tries to inline the virtual text. Use 'eol' to set to end of line
        virt_text_pos = vim.fn.has 'nvim-0.10' == 1 and 'inline' or 'eol',

        -- experimental features:
        all_frames = false, -- show virtual text for all stack frames not only current. Only works for debugpy on my machine.
        virt_lines = false, -- show virtual lines instead of virtual text (will flicker!)
        virt_text_win_col = nil, -- position the virtual text at a fixed window column (starting from the first text column) ,
        -- e.g. 80 to position at column 80, see `:h nvim_buf_set_extmark()`
      }

      require('dap-go').setup {
        -- Additional delve flags
        delve = {
          -- Set the time out for delve to initialize (in milliseconds)
          initialize_timeout_sec = 20,
          -- A string of delve command line arguments.
          -- See `dlv help` for list of supported args.
          args = {},
          -- Whether to log the delve output to a file (useful for debugging delve itself)
          log_output = false,
        },
        -- Go-specific configurations
        build_flags = '', -- You can add build flags like "-tags=integration"
      }

      -- Better key mappings for Mac laptops
      -- Leader-based mappings (more accessible than F-keys)
      vim.keymap.set('n', '<leader>db', dap.toggle_breakpoint, { desc = 'Toggle Breakpoint' })
      vim.keymap.set('n', '<leader>dc', dap.continue, { desc = 'Continue' })
      vim.keymap.set('n', '<leader>dC', dap.run_to_cursor, { desc = 'Run to Cursor' })

      -- Stepping with easy-to-reach keys
      vim.keymap.set('n', '<leader>ds', dap.step_into, { desc = 'Step Into' })
      vim.keymap.set('n', '<leader>dn', dap.step_over, { desc = 'Step Over' })
      vim.keymap.set('n', '<leader>do', dap.step_out, { desc = 'Step Out' })
      vim.keymap.set('n', '<leader>dr', dap.restart, { desc = 'Restart' })
      vim.keymap.set('n', '<leader>dq', dap.close, { desc = 'Quit Debug' })

      -- Evaluation and UI
      vim.keymap.set('n', '<leader>de', function()
        require('dapui').eval(nil, { enter = true })
      end, { desc = 'Evaluate Expression' })

      vim.keymap.set('n', '<leader>du', function()
        require('dapui').toggle()
      end, { desc = 'Toggle Debug UI' })

      dap.listeners.before.attach.dapui_config = function()
        ui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        ui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        ui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        ui.close()
      end
    end,
  },
}
