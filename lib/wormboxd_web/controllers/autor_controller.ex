defmodule WormboxdWeb.AutorController do
  @moduledoc "Página do autor (Autor.jsx), pelo slug: /autores/clarice-lispector."
  use WormboxdWeb, :controller

  alias Wormboxd.Catalogo

  def show(conn, %{"slug" => slug}) do
    autor = Catalogo.get_autor_por_slug!(slug)

    render(conn, :show,
      page_title: autor.nome,
      autor: autor,
      livros: Catalogo.livros_do_autor(autor.id),
      # nota média do autor = média de todas as avaliações dos livros dele
      resumo: Catalogo.resumo_autor(autor.id)
    )
  end
end
