local wt_focus = require("wt_focus")

-- fake repo lookup: path prefix -> git common dir
local function repo_of(map)
  return function(path)
    for prefix, common in pairs(map) do
      if path:sub(1, #prefix) == prefix then return common end
    end
  end
end

describe("wt_focus.resolve", function()
  local repo = repo_of({
    ["/r/app"] = "/r/app/.git",
    ["/r/app-wt"] = "/r/app/.git",
    ["/r/other"] = "/r/other/.git",
  })

  it("stays put when WT_FOCUS is unset or empty", function()
    assert.is_nil(wt_focus.resolve(nil, "/r/app", repo))
    assert.is_nil(wt_focus.resolve("", "/r/app", repo))
  end)

  it("stays put when already in the focus dir", function()
    assert.is_nil(wt_focus.resolve("/r/app", "/r/app", repo))
  end)

  it("jumps to the focus worktree when cwd is in the same repo", function()
    assert.equals("/r/app-wt", wt_focus.resolve("/r/app-wt", "/r/app", repo))
  end)

  it("stays put when cwd belongs to a different repo", function()
    assert.is_nil(wt_focus.resolve("/r/app", "/r/other", repo))
  end)

  it("stays put when cwd is not in any git repo", function()
    assert.is_nil(wt_focus.resolve("/r/app", "/tmp/scratch", repo))
  end)
end)
