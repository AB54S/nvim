local M = {}

--- Decide where nvim should cd on startup.
--- Only follows WT_FOCUS when cwd is in the same git repo (any worktree of it),
--- so launching nvim in an unrelated directory keeps that directory.
---@param focus string|nil value of $WT_FOCUS
---@param cwd string current working directory
---@param common_dir fun(path: string): string|nil git common dir for a path
---@return string|nil target directory, or nil to stay put
function M.resolve(focus, cwd, common_dir)
  if not focus or focus == "" or focus == cwd then return nil end
  local cwd_repo = common_dir(cwd)
  if cwd_repo and cwd_repo == common_dir(focus) then return focus end
  return nil
end

--- git common dir (shared by all worktrees of a repo) for a path.
function M.git_common_dir(path)
  local out = vim.fn.systemlist({ "git", "-C", path, "rev-parse", "--path-format=absolute", "--git-common-dir" })
  if vim.v.shell_error ~= 0 then return nil end
  return out[1]
end

return M
