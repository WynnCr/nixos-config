-- ui2: Neovim 0.12's redesigned cmdline and message layer.
local ok, ui2 = pcall(require, "vim._core.ui2")
if not ok then
  return
end

local classic_messagesopt = vim.o.messagesopt

-- Newer releases drop config keys over time (0.13 moved the message timeout into
-- 'messagesopt'). Take out whatever ui2 says was removed and try again.
local function drop(cfg, path)
  local node = cfg
  local keys = vim.split(path, ".", { plain = true })
  for i = 1, #keys - 1 do
    node = type(node) == "table" and node[keys[i]] or nil
  end
  if type(node) == "table" and node[keys[#keys]] ~= nil then
    node[keys[#keys]] = nil
    return true
  end
end

local function enable()
  vim.o.cmdheight = 0
  vim.o.messagesopt = classic_messagesopt
  -- Where the toast timeout lives depends on the release; the wrong one is ignored.
  pcall(function()
    vim.o.messagesopt = classic_messagesopt .. ",timeout:3500"
  end)
  local cfg = {
    enable = true,
    msg = {
      targets = "msg", -- floating, auto-dismissing messages (cmdheight=0)
      cmd = { height = 0.5 },
      dialog = { height = 0.5 },
      msg = { height = 0.35, timeout = 3500 },
      pager = { height = 0.8 },
    },
  }
  for _ = 1, 8 do
    local done, err = pcall(ui2.enable, cfg)
    if done then
      return
    end
    local removed = tostring(err):match('config key "([%w_.]+)" was removed')
    if not (removed and drop(cfg, removed)) then
      return vim.notify("ui2: " .. tostring(err), vim.log.levels.WARN)
    end
  end
end

-- Parsers that Neovim itself relies on: ui2 highlights the cmdline with "vim",
-- and the help, Lua, Markdown and query ftplugins start tree-sitter directly.
-- Official builds bundle them; some distribution packages do not.
local core = { "c", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline" }

local function missing()
  return vim.tbl_filter(function(lang)
    return not vim.treesitter.language.add(lang)
  end, core)
end

local function ready()
  return vim.treesitter.language.add("vim") == true
end

local absent = missing()
if ready() then
  enable()
else
  -- Classic cmdline until the parser exists, without blocking hit-enter prompts.
  vim.o.cmdheight = 1
  vim.o.messagesopt = "wait:500,history:500"
end

if #absent > 0 then
  vim.api.nvim_create_autocmd("UIEnter", {
    once = true,
    callback = vim.schedule_wrap(function()
      require("ak.plugins.treesitter").install(absent)
      if ready() then
        return
      end
      -- Switch ui2 on as soon as the parser lands (checks for five minutes).
      local timer, tries = assert(vim.uv.new_timer()), 0
      timer:start(
        500,
        500,
        vim.schedule_wrap(function()
          if timer:is_closing() then
            return
          end
          tries = tries + 1
          local ok_ready = ready()
          if ok_ready or tries >= 600 then
            timer:close()
            -- Don't swap the message UI while a command is being typed.
            if ok_ready then
              if vim.fn.mode() == "c" then
                vim.api.nvim_create_autocmd(
                  "CmdlineLeave",
                  { once = true, callback = vim.schedule_wrap(enable) }
                )
              else
                enable()
              end
            end
          end
        end)
      )
    end),
  })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ak.ui2", {}),
  pattern = { "msg", "pager", "dialog", "cmd" },
  callback = function(ev)
    local kind = ev.match
    vim.schedule(function()
      for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
        if vim.api.nvim_win_is_valid(win) and kind ~= "cmd" then
          vim.wo[win].winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,Search:NONE,CurSearch:NONE"
        end
      end
    end)
  end,
})
