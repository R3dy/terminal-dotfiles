-- ~/.config/nvim/lua/plugins/avante.lua
local function choose_provider()
  if vim.env.ANTHROPIC_API_KEY and #vim.env.ANTHROPIC_API_KEY > 0 then
    return "anthropic"
  elseif vim.env.OPENAI_API_KEY and #vim.env.OPENAI_API_KEY > 0 then
    return "openai"
  else
    return "ollama"
  end
end

return {
  {
    "yetone/avante.nvim",
    -- load early so commands always exist
    lazy = false,
    version = false, -- always use latest commit
    build = (vim.fn.has("win32") ~= 0)
        and "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false"
        or "make",

    opts = {
      ----------------------------------------------------------------------
      -- GENERAL
      ----------------------------------------------------------------------
      instructions_file = "avante.md",
      mode = "agentic",
      provider = choose_provider(),

      ----------------------------------------------------------------------
      -- PROVIDER CONFIG
      ----------------------------------------------------------------------
      providers = {
        --------------------------------------------------------------------
        --  Ollama  (local LLM via HTTP)
        --------------------------------------------------------------------
        ollama = {
          endpoint = "http://127.0.0.1:11434",
          model = "qwen3-coder:30b",     -- use 8B for responsiveness
          temperature = 0.35,
          max_tokens = 4096,
          top_k = 40,
          repeat_penalty = 1.1,
          timeout = 60000,           -- 60 s instead of 3 min
          stream = true,             -- show partial tokens
          mcp = {
            use_hub = true,
            hub = { host = "127.0.0.1", port = 3991 },
          },
          debug = false,
        },

        --------------------------------------------------------------------
        --  OpenAI fallback
        --------------------------------------------------------------------
        openai = {
          model = "gpt-4o-mini",
          max_tokens = 4096,
          timeout = 60000,
          extra_request_body = {
            temperature = 0.3,
          },
        },

        --------------------------------------------------------------------
        --  Anthropic fallback
        --------------------------------------------------------------------
        anthropic = {
          model = "claude-3-5-sonnet-20240620",
          max_tokens = 4096,
          timeout = 60000,
          extra_request_body = {
            temperature = 0.2,
          },
        },
      },

      ----------------------------------------------------------------------
      -- SYSTEM PROMPT: advertise available tools from MCP Hub
      ----------------------------------------------------------------------
      system_prompt = function()
        local hub_ok, hub = pcall(require, "mcphub")
        if hub_ok and hub and hub.get_hub_instance then
          local instance = hub.get_hub_instance()
          if instance and instance.get_active_servers_prompt then
            return instance:get_active_servers_prompt()
          end
        end
        return ""
      end,

      ----------------------------------------------------------------------
      -- CUSTOM TOOLS: merge built-ins + MCP bridge
      ----------------------------------------------------------------------
      custom_tools = function()
        local result = {}

        -- ①  load Avante built-ins (works for all versions)
        local ok, tools_mod = pcall(require, "avante.llm_tools")
        if ok and tools_mod then
          if type(tools_mod.get_all) == "function" then
            local builtins = tools_mod.get_all()
            if type(builtins) == "table" then
              for _, tool in ipairs(builtins) do
                if type(tool) == "table" then
                  table.insert(result, tool)
                end
              end
            end
          else
            for _, tool in pairs(tools_mod) do
              if type(tool) == "table" and tool.name then
                table.insert(result, tool)
              end
            end
          end
        end

        -- ②  append the MCP Hub bridge
        local ok_ext, ext = pcall(require, "mcphub.extensions.avante")
        if ok_ext and ext and type(ext.mcp_tool) == "function" then
          local bridge = ext.mcp_tool()
          if type(bridge) == "table" then
            table.insert(result, bridge)
          end
        end

        return result
      end,
    },

    ------------------------------------------------------------------------
    -- DEPENDENCIES
    ------------------------------------------------------------------------
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
      { "ravitemer/mcphub.nvim", build = "npm install -g mcp-hub@latest" },
    },

    ------------------------------------------------------------------------
    -- KEYMAPS
    ------------------------------------------------------------------------
    keys = {
      { "<leader>aa", function() require("avante.api").ask() end, desc = "Avante: Ask (sidebar)" },
      { "<leader>an", function() require("avante.api").ask({ new = true }) end, desc = "Avante: New ask (float)" },
      { "<leader>as", "<cmd>AvanteSwitchProvider<cr>", desc = "Avante: Switch Provider" },
      { "<leader>ah", "<cmd>AvanteHistory<cr>", desc = "Avante: History" },
      { "<leader>mh", "<cmd>MCPHub<cr>", desc = "Open MCP Hub UI" },
    },
  },
}

