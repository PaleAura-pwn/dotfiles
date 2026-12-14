-- Java (LazyVim lang.java extra) for the java desk. Mason's jdtls download is a
-- dead Eclipse snapshot link, so jdtls comes from Homebrew without lombok. It needs a
-- newer JDK than the Java 21 that ~/.zshrc puts in JAVA_HOME, so it runs on Homebrew's
-- latest openjdk while checking code against Java 21, which is what `java` runs.
-- A folder of loose .java files is its own project. Run/reset keys: after/ftplugin/java.lua.
local jdk21 = vim.fn.trim(vim.fn.system("/usr/libexec/java_home -v21"))

return {
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { jdtls = { mason = false } } },
  },
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      opts.cmd = { "env", "JAVA_HOME=/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home", "/opt/homebrew/bin/jdtls" }
      opts.root_dir = function(path)
        return vim.fs.root(path, vim.lsp.config.jdtls.root_markers) or vim.fs.dirname(path)
      end
      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = { configuration = { runtimes = { { name = "JavaSE-21", path = jdk21, default = true } } } },
      })
    end,
  },
}
