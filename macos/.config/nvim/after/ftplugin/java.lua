-- Java practice (java-desk, tmux window 5).
--   Ctrl+B        save and run this file with `java File.java`, in the tmux pane marked
--                 @role run in this window (stdin works there, for Scanner), else a split.
--   Ctrl+Shift+B  reset the file to a boilerplate class named after it (u undoes it).
-- kitty sends Ctrl+Shift+B as Shift+F12 (kitty.conf), which nvim may read as <S-F12> or <F24>.

local function run_pane()
  if not vim.env.TMUX then return nil end
  local lines = vim.fn.systemlist({ "tmux", "list-panes", "-t", vim.env.TMUX_PANE or "", "-F", "#{pane_id} #{@role}" })
  for _, l in ipairs(lines) do
    local id, role = l:match("^(%S+) (%S+)$")
    if role == "run" then return id end
  end
end

local function run()
  vim.cmd("stopinsert")
  vim.cmd("silent update")
  local dir, name = vim.fn.expand("%:p:h"), vim.fn.expand("%:t")
  local cmd = "clear; cd " .. vim.fn.shellescape(dir) .. " && java " .. vim.fn.shellescape(name)
  local pane = run_pane()
  if pane then
    vim.fn.system({ "tmux", "send-keys", "-t", pane, "-X", "cancel" }) -- leave copy mode, if in it
    vim.fn.system({ "tmux", "send-keys", "-t", pane, "C-c" })        -- stop the last run
    vim.fn.system({ "tmux", "send-keys", "-t", pane, "-l", cmd })
    vim.fn.system({ "tmux", "send-keys", "-t", pane, "Enter" })
  else
    vim.cmd("botright 12split | terminal " .. cmd)
    vim.cmd("startinsert")
  end
end

local function reset()
  local class = vim.fn.expand("%:t:r")
  if class == "" then class = "Main" end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, {
    "import java.util.*;",
    "",
    "public class " .. class .. " {",
    "    public static void main(String[] args) {",
    "        ",
    "    }",
    "}",
  })
  vim.api.nvim_win_set_cursor(0, { 5, 8 })
  vim.cmd("startinsert!")
end

for _, lhs in ipairs({ "<C-b>" }) do
  vim.keymap.set({ "n", "i" }, lhs, run, { buffer = true, desc = "Run Java file" })
end
for _, lhs in ipairs({ "<C-S-b>", "<S-F12>", "<F24>" }) do
  vim.keymap.set({ "n", "i" }, lhs, reset, { buffer = true, desc = "Reset to Java boilerplate" })
end
