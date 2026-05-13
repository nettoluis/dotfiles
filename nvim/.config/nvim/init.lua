-- init.lua

-- Carrega as opções básicas
require("user.options")

-- Carrega os atalhos de teclado
require("user.keymaps")

-- Carrega a configuração de plugins
require("user.plugins")

-- Autocomando para arquivos .java
vim.api.nvim_create_autocmd("BufNewFile", {
  pattern = "*.java",
  callback = function()
    -- Pega o nome do arquivo sem a extensão
    local filename = vim.fn.expand("%:t:r")
    -- Cria o template da classe
    local content = {
      "import java.util.*;",
      "",
      "class " .. filename .. " {",
      "    public static void main(String[] args) {",
      "        ",
      "    }",
      "}",
    }
    -- Insere o conteúdo na linha 1 e define a linha 4 como ativa
    vim.api.nvim_buf_set_lines(0, 0, -1, false, content)
    vim.api.nvim_win_set_cursor(0, {4, 8})
  end,
})
