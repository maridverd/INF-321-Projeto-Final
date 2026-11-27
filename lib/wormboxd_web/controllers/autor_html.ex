defmodule WormboxdWeb.AutorHTML do
  use WormboxdWeb, :html

  embed_templates "autor_html/*"

  @doc "Nascimento, Natural de e Falecimento — só os que existem."
  def fatos(autor) do
    [
      {"Nascimento", data_por_extenso(autor.nascimento)},
      {"Natural de", autor.local},
      {"Falecimento", data_por_extenso(autor.falecimento)}
    ]
    |> Enum.reject(fn {_, valor} -> is_nil(valor) end)
  end
end
