return {
  dir = vim.fn.expand("~/projects/dsx/packages/dsx_tree_sitter"),
  name = "dsx-tree-sitter",
  lazy = false,
  config = function(plugin)
    -- Read the grammar's queries/ layout into Neovim's per-language query cache.
    -- Build here with: npx tree-sitter build --output dsx.so
    vim.treesitter.language.add("dsx", { path = plugin.dir .. "/dsx.so" })
    for _, name in ipairs({ "highlights", "injections" }) do
      local query = vim.fn.readfile(plugin.dir .. "/queries/" .. name .. ".scm")
      vim.treesitter.query.set("dsx", name, table.concat(query, "\n"))
    end
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "dsx",
      callback = function(event)
        vim.treesitter.start(event.buf, "dsx")
      end,
    })
  end,
}
