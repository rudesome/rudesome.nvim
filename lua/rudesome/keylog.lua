-- Temporary key logger for workflow analysis; remove this module when done.
-- Log: stdpath("state")/keylog/YYYY-MM-DD.tsv, lines of "<epoch>\t<mode>\t<filetype>\t<key>".
-- Privacy: terminal mode is never logged; in insert/cmdline only special keys
-- (<Esc>, <Tab>, <C-n>, ...) are kept, never typed text; ':' commands are logged
-- on execution, search text and input()/password prompts are not.

local dir = vim.fn.stdpath("state") .. "/keylog"
local buf = {}

local function flush()
  if #buf == 0 then return end
  local f = io.open(dir .. "/" .. os.date("%Y-%m-%d") .. ".tsv", "a")
  if f then
    f:write(table.concat(buf, "\n"), "\n")
    f:close()
  end
  buf = {}
end

local function log(mode, key)
  local line = table.concat({ os.time(), mode, vim.bo.filetype, key }, "\t")
  buf[#buf + 1] = line
  if #buf >= 200 then flush() end
end

-- keys that are typed text in insert/cmdline mode even though keytrans() brackets them
local TEXT = { ["<Space>"] = true, ["<lt>"] = true, ["<Bslash>"] = true, ["<Bar>"] = true }

local function init()
  vim.fn.mkdir(dir, "p")
  local ns = vim.api.nvim_create_namespace("rudesome.keylog")

  vim.on_key(function(_, typed)
    if not typed or typed == "" then return end -- keys produced by mappings, not by you
    local mode = vim.api.nvim_get_mode().mode
    local m = mode:sub(1, 1)
    if m == "t" then return end
    local key = vim.fn.keytrans(typed)
    if (m == "i" or m == "R" or m == "c") and (key:sub(1, 1) ~= "<" or TEXT[key]) then
      return
    end
    log(mode, key)
  end, ns)

  local group = vim.api.nvim_create_augroup("rudesome.keylog", { clear = true })
  vim.api.nvim_create_autocmd("CmdlineLeave", {
    group    = group,
    pattern  = ":",
    callback = function()
      if not vim.v.event.abort then log("cmd", ":" .. vim.fn.getcmdline()) end
    end,
  })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "FocusLost" }, { group = group, callback = flush })
end

return { init = init }
