defmodule Wormboxd.Catalogo.Imagens do
  @moduledoc """
  Capas dos livros e fotos dos autores do catálogo.

  As imagens são arquivos dentro do projeto (vão para o git) e o banco guarda
  só o caminho, que é o que o `<img src>` usa:

      priv/static/images/capas/<título em slug>.jpg  ->  livros.capa  = "/images/capas/..."
      priv/static/images/autores/<slug do autor>.jpg ->  autores.foto = "/images/autores/..."

  Ex.: "Memórias Póstumas de Brás Cubas" -> `capas/memorias-postumas-de-bras-cubas.jpg`
  e Clarice Lispector -> `autores/clarice-lispector.jpg`. Aceita .jpg, .jpeg, .png e .webp.

  Usado pelo `priv/repo/seeds.exs` e pelo `priv/repo/imagens.exs`
  (os dois rodam com `mix run` na raiz do projeto).
  """
  alias Wormboxd.Catalogo.Autor

  @extensoes ~w(.jpg .jpeg .png .webp)

  @doc "Pasta das imagens de um tipo (\"capas\" ou \"autores\"), a partir da raiz do projeto."
  def pasta(tipo), do: Path.join(["priv", "static", "images", tipo])

  @doc "Nome do arquivo da capa, sem extensão: \"A Hora da Estrela\" -> \"a-hora-da-estrela\"."
  def nome_capa(titulo), do: Autor.slugify(titulo)

  @doc "Caminho da capa do livro (\"/images/capas/...\") ou nil se o arquivo não existe."
  def capa(titulo), do: caminho("capas", nome_capa(titulo))

  @doc "Caminho da foto do autor (\"/images/autores/...\") ou nil se o arquivo não existe."
  def foto(slug), do: caminho("autores", slug)

  defp caminho(tipo, nome) do
    Enum.find_value(@extensoes, fn ext ->
      if File.exists?(Path.join(pasta(tipo), nome <> ext)), do: "/images/#{tipo}/#{nome}#{ext}"
    end)
  end
end
