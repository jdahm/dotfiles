local M = {}

local function read(path)
  return table.concat(vim.fn.readfile(path), "\n") .. "\n"
end

local function write_json(path, data)
  -- Resolve mise's symlink so replacing the lockfile keeps the link in place.
  path = vim.uv.fs_realpath(path) or path
  local json = vim.json.encode(data, { indent = "  ", sort_keys = true })
  local fd, temp = assert(vim.uv.fs_mkstemp(path .. ".XXXXXX"))
  local written, err = vim.uv.fs_write(fd, json .. "\n", 0)
  vim.uv.fs_close(fd)
  if written == #json + 1 then
    local renamed
    renamed, err = vim.uv.fs_rename(temp, path)
    if renamed then
      return
    end
  end
  vim.uv.fs_unlink(temp)
  error(err or ("Could not write " .. path))
end

local function git(plugin, args)
  return vim.system(vim.list_extend({ "git", "-C", plugin.path }, args), { text = true }):wait()
end

local function ancestor(plugin, before, after)
  if before == after then
    return true
  end
  return git(plugin, { "merge-base", "--is-ancestor", before, after }).code == 0
end

local function review(lock_path, original, lock, updates, days)
  local lines = {
    ("Plugin commits at least %d day(s) old"):format(days),
    "",
    "Use :write to record these revisions in the lockfile, or :quit to cancel.",
    "Then restart Neovim and run :packupdate ++lockfile to apply them.",
  }
  for _, update in ipairs(updates) do
    local plugin, rev = update.plugin, update.rev
    local log = git(plugin, { "log", "--oneline", "--no-color", plugin.rev .. ".." .. rev })
    assert(log.code == 0, log.stderr)
    lines[#lines + 1] = ""
    lines[#lines + 1] = ("%s  %s -> %s"):format(plugin.spec.name, plugin.rev:sub(1, 12), rev:sub(1, 12))
    vim.list_extend(lines, vim.split(vim.trim(log.stdout), "\n"))
  end

  vim.cmd.tabnew()
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_name(buf, "pack-update-aged://review/" .. buf)
  vim.bo[buf].buftype = "acwrite"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].modified = false
  vim.api.nvim_create_autocmd("BufWriteCmd", {
    buffer = buf,
    callback = function()
      assert(read(lock_path) == original, "The plugin lockfile changed. Close this tab and run :PackUpdateAged again.")
      for _, update in ipairs(updates) do
        local plugin = update.plugin
        local head = git(plugin, { "rev-parse", "HEAD" })
        assert(head.code == 0 and vim.trim(head.stdout) == plugin.rev,
          plugin.spec.name .. " changed. Close this tab and run :PackUpdateAged again.")
        lock.plugins[plugin.spec.name].rev = update.rev
      end
      write_json(lock_path, lock)
      vim.api.nvim_buf_delete(buf, {})
      vim.notify("Plugin revisions saved. Restart Neovim and run :packupdate ++lockfile.")
    end,
  })
end

function M.run(args)
  local days = args == "" and 7 or tonumber(args)
  if not days or days <= 0 or days % 1 ~= 0 then
    vim.notify("PackUpdateAged expects a positive whole number of days.", vim.log.levels.ERROR)
    return
  end

  local cutoff = os.time() - days * 24 * 60 * 60
  local lock_path = vim.o.packlockfile
  local original = read(lock_path)
  local lock = vim.json.decode(original)
  local updates, skipped = {}, {}

  for _, plugin in ipairs(vim.pack.get(nil, { offline = false })) do
    local name, src = plugin.spec.name, plugin.spec.src
    local locked = lock.plugins[name]
    if plugin.active and locked and locked.src == src then
      if plugin.rev ~= locked.rev or not plugin.rev_to or not ancestor(plugin, plugin.rev, plugin.rev_to) then
        skipped[#skipped + 1] = name
      elseif plugin.rev ~= plugin.rev_to then
        -- First-parent history follows the upstream branch through merges.
        local result = git(plugin, {
          "rev-list", "--first-parent", "--max-count=1", "--before=@" .. cutoff,
          plugin.rev .. ".." .. plugin.rev_to,
        })
        local rev = vim.trim(result.stdout)
        if result.code ~= 0 then
          skipped[#skipped + 1] = name
        elseif rev ~= "" and ancestor(plugin, plugin.rev, rev) then
          updates[#updates + 1] = { plugin = plugin, rev = rev }
        end
      end
    end
  end

  if #skipped > 0 then
    vim.notify("Could not check updates for " .. table.concat(skipped, ", ")
      .. ". Check the fetch, upstream history, or installed revisions.", vim.log.levels.WARN)
  end
  if #updates == 0 then
    vim.notify(("No eligible plugin commits are at least %d day(s) old."):format(days))
    return
  end
  review(lock_path, original, lock, updates, days)
end

return M
