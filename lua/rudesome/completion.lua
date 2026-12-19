-- Built-in completion (0.12): LSP buffers use vim.lsp.completion, other buffers
-- use 'autocomplete' on buffer words, the cmdline uses wildtrigger().
local function init()
  local map = vim.keymap.set

  vim.o.autocomplete = true

  vim.api.nvim_create_autocmd("LspAttach", {
    group    = vim.api.nvim_create_augroup("rudesome.completion", { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if not client or not client:supports_method("textDocument/completion") then
        return
      end
      -- 'autocomplete' + the async LSP omnifunc fight over the menu, so LSP owns it here
      vim.bo[args.buf].autocomplete = false

      -- trigger on every keyword char, not only the server's triggerCharacters
      local provider = client.server_capabilities.completionProvider
      local chars = vim.deepcopy(provider.triggerCharacters or {})
      for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_"):gmatch(".") do
        table.insert(chars, c)
      end
      provider.triggerCharacters = chars

      vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
      map("i", "<C-Space>", vim.lsp.completion.get, { buf = args.buf, desc = "LSP completion" })
    end,
  })

  -- Tab / S-Tab: cycle the menu, else jump in an active snippet, else a literal tab
  map({ "i", "s" }, "<Tab>", function()
    if vim.fn.pumvisible() == 1 then return "<C-n>" end
    if vim.snippet.active({ direction = 1 }) then return "<Cmd>lua vim.snippet.jump(1)<CR>" end
    return "<Tab>"
  end, { expr = true, desc = "Next completion / snippet jump" })

  map({ "i", "s" }, "<S-Tab>", function()
    if vim.fn.pumvisible() == 1 then return "<C-p>" end
    if vim.snippet.active({ direction = -1 }) then return "<Cmd>lua vim.snippet.jump(-1)<CR>" end
    return "<S-Tab>"
  end, { expr = true, desc = "Prev completion / snippet jump" })

  -- <CR> only accepts an explicitly selected item (<C-y> also expands LSP snippets / edits)
  map("i", "<CR>", function()
    if vim.fn.pumvisible() == 0 then return "<CR>" end
    return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<C-y>" or "<C-e><CR>"
  end, { expr = true, desc = "Accept selected completion" })

  -- Cmdline autocompletion for : / ?
  vim.o.wildmode = "noselect:lastused,full"
  vim.api.nvim_create_autocmd("CmdlineChanged", {
    group    = vim.api.nvim_create_augroup("rudesome.cmdline_complete", { clear = true }),
    pattern  = { ":", "/", "?" },
    callback = function() vim.fn.wildtrigger() end,
  })
  -- keep <Up>/<Down> as history navigation while the wildmenu is open
  map("c", "<Up>", function() return vim.fn.wildmenumode() == 1 and "<C-e><Up>" or "<Up>" end, { expr = true })
  map("c", "<Down>", function() return vim.fn.wildmenumode() == 1 and "<C-e><Down>" or "<Down>" end, { expr = true })
end

return { init = init }
