local M = {}

local function history_file_for_shell()
  local shell = vim.env.SHELL or ""
  local histfile = vim.fn.expand("$HISTFILE")
  if histfile ~= "" then
    return histfile
  end

  if shell:match("zsh") then
    return vim.fn.expand("~/.zsh_history")
  elseif shell:match("bash") then
    return vim.fn.expand("~/.bash_history")
  elseif shell:match("fish") then
    return vim.fn.expand("~/.local/share/fish/fish_history")
  end

  return nil
end

-- zsh "metafies" any byte >= 0x80 (and a few control bytes) in its history
-- file: the byte is replaced with the two-byte sequence 0x83, byte XOR 0x20.
-- This protects embedded newlines/backslashes, but it also means UTF-8
-- encoded text (e.g. Chinese) is stored escaped and must be reversed here,
-- otherwise it shows up as garbled characters.
local function unmetafy(str)
  if not str:find("\131", 1, true) then
    return str
  end
  local out = {}
  local i, len = 1, #str
  while i <= len do
    local byte = str:byte(i)
    if byte == 0x83 and i < len then
      local nxt = str:byte(i + 1)
      local decoded = (nxt % 64 >= 32) and (nxt - 32) or (nxt + 32)
      out[#out + 1] = string.char(decoded)
      i = i + 2
    else
      out[#out + 1] = string.char(byte)
      i = i + 1
    end
  end
  return table.concat(out)
end

local function clean_line(line)
  local shell = vim.env.SHELL or ""

  if not line or line == "" then
    return ""
  end

  if shell:match("zsh") then
    line = unmetafy(line)
  end

  -- trim whitespace
  line = line:gsub("^%s+", ""):gsub("%s+$", "")
  if line == "" then
    return ""
  end

  if shell:match("fish") then
    -- fish history file is YAML-like; lines look like "- cmd: echo hi"
    line = line:gsub("^%s*%-%s*cmd:%s*", "")
  elseif shell:match("zsh") then
    -- zsh extended history: ": 1700000000:0;command here"
    line = line:match("^:%s*%d+:%d+;(.+)$")
  elseif shell:match("bash") then
    -- bash HISTTIMEFORMAT timestamps in history files start with '#'
    -- #1680589220
    -- ls
    if line:match("^%s*#") then
      return ""
    end
  end

  return line
end

local function read_file_lines(path)
  if not path or path == "" then
    return {}
  end
  if vim.fn.filereadable(path) ~= 1 then
    return {}
  end
  local lines = {}
  local ok, fh = pcall(io.open, path, "r")
  if not ok or not fh then
    return lines
  end
  for line in fh:lines() do
    local cleaned = clean_line(line)
    if cleaned ~= "" then
      table.insert(lines, cleaned)
    end
  end
  fh:close()
  return lines
end

M.get_shell_history = function()
  local hist_file = history_file_for_shell()
  local file_lines = read_file_lines(hist_file)
  -- reverse the file lines to show the most recent entries first
  for i = 1, math.floor(#file_lines / 2) do
    file_lines[i], file_lines[#file_lines - i + 1] = file_lines[#file_lines - i + 1], file_lines[i]
  end

  return file_lines
end

function M.partial(fn, ...)
  local args = { ... }
  args.n = #args
  return function(...)
    for idx = args.n + 1, #args do args[idx] = nil end -- clear previous values
    for idx, val in ipairs({ ... }) do
      args[args.n + idx] = val
    end
    return fn(unpack(args))
  end
end

return M
