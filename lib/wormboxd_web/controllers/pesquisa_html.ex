defmodule WormboxdWeb.PesquisaHTML do
  use WormboxdWeb, :html

  embed_templates "pesquisa_html/*"

  @doc "Link de um gênero: seleciona, ou tira o filtro se ele já estiver selecionado."
  def link_genero(q, atual, genero) do
    pesquisa_url(q, if(atual == genero, do: nil, else: genero))
  end

  @doc "/pesquisa com o texto e o gênero (os vazios ficam de fora)."
  def pesquisa_url(q, genero) do
    query = Enum.reject([q: q, genero: genero], fn {_, v} -> v in [nil, ""] end)
    if query == [], do: "/pesquisa", else: "/pesquisa?" <> URI.encode_query(query)
  end

  def quantidade(1), do: "1 livro"
  def quantidade(n), do: "#{n} livros"

  def vazio(q, genero) when q != "" do
    em = if genero, do: " em #{genero}", else: ""
    "Nenhum livro encontrado para \"#{q}\"#{em}. Confira a grafia ou tente outro título ou autor."
  end

  def vazio(_q, genero), do: "Ainda não há livros em #{genero}. Escolha outro gênero."
end
