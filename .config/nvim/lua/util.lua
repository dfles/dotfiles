local M = {}

--- True when any of `bins` is executable on PATH.
---@param bins string|string[]
---@return boolean
function M.has(bins)
  if type(bins) == "string" then
    bins = { bins }
  end
  return vim.iter(bins):any(function(bin)
    return vim.fn.executable(bin) == 1
  end)
end

return M
