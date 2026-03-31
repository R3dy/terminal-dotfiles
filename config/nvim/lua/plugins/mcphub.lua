-- ~/.config/nvim/lua/plugins/mcphub.lua
return {
  "ravitemer/mcphub.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  build = "npm install -g mcp-hub@latest",
  event = "VeryLazy",

  config = function()
    local is_headless = #vim.api.nvim_list_uis() == 0
    local ok, mcphub = pcall(require, "mcphub")
    if not ok then
      vim.notify("Failed to load mcphub.nvim", vim.log.levels.ERROR)
      return
    end

    mcphub.setup({
      port = 3991,  -- must match what you used in avante.lua
      config = vim.fn.expand("~/.config/nvim/mcpservers.json"),

      --------------------------------------------------------------------
      -- Logging / Debug
      --------------------------------------------------------------------
      log = {
        level = vim.log.levels.INFO,
        to_file = true,
      },

      --------------------------------------------------------------------
      -- Tool filtering: block or allow specific tools
      --------------------------------------------------------------------
      tool_filter = function(tool)
        local blocklist = {
          --write_to_file = true,
          --attempt_completion = true,
          --read_definitions = true,
        }

        if blocklist[tool.name] then
          vim.notify("Blocked tool: " .. tool.name, vim.log.levels.DEBUG)
          return false
        end

        return true
      end,

      --------------------------------------------------------------------
      -- Optional workspace support (auto-reload when you cd)
      --------------------------------------------------------------------
      workspace = {
        enabled = not is_headless,
        look_for = {
          ".mcphub/servers.json",
          ".cursor/mcp.json",
          ".vscode/mcp.json",
        },
        reload_on_dir_changed = true,
        port_range = { min = 40000, max = 41000 },
      },
    })

    -- ✅ DO NOT call mcphub.start_server() here — setup() starts it automatically.
  end,
}
