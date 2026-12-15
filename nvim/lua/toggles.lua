-- Toggles that are remembered across files, projects and restarts.
-- Saved as JSON in stdpath("state"), outside the (read-only) Nix store.

local M = {}

local path = vim.fn.stdpath("state") .. "/toggles.json"
local state = { inlay_hints = false, copilot = true } -- defaults for the first run

local ok, saved = pcall(function()
	return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
end)
if ok and type(saved) == "table" then
	state = vim.tbl_extend("force", state, saved)
end

function M.get(name)
	return state[name]
end

function M.flip(name)
	state[name] = not state[name]
	vim.fn.mkdir(vim.fn.stdpath("state"), "p")
	vim.fn.writefile({ vim.json.encode(state) }, path)
	return state[name]
end

return M
