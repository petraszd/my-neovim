local _M = {}

--- @param bufnr number
--- @return string|nil
local function get_testid(bufnr)
  local node = vim.treesitter.get_node({ bufnr = bufnr })
  if node == nil then
    vim.notify("ERROR: Can't get current treesitter node.", vim.log.levels.ERROR)
    return nil
  end

  while node ~= nil do
    if node:type() == "function_definition" then
      local name_nodes = node:field("name")
      if #name_nodes == 1 then
        local name_node = name_nodes[1]
        local func_name = vim.treesitter.get_node_text(name_node, bufnr)
        if func_name:sub(1, 5) == "test_" then
          local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":.")
          return path .. "::" .. func_name
        end
      end
    end
    node = node:parent()
  end

  return nil
end

--- @param bufnr number
--- @return nil
_M.copy = function(bufnr)
  local testid = get_testid(bufnr)
  if testid ~= nil then
    vim.fn.setreg("+", testid)
    vim.notify("Coppied: " .. testid, vim.log.levels.INFO)
  else
    vim.notify("ERROR: You probably are not within a test function.", vim.log.levels.ERROR)
  end
end

return _M
