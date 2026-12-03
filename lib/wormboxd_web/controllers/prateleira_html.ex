defmodule WormboxdWeb.PrateleiraHTML do
  use WormboxdWeb, :html

  embed_templates "prateleira_html/*"

  def quantidade(1), do: "1 livro"
  def quantidade(n), do: "#{n} livros"
end
