defmodule WormboxdWeb.PrateleiraController do
  @moduledoc """
  "Ver todos" das prateleiras da Home: a prateleira inteira em grade.

      /prateleiras/lendo-agora    -> todos os livros com status "lendo"
      /prateleiras/recomendados   -> todos os recomendados (a Home mostra só os 10 primeiros)

  Os cards abrem o modal do livro na própria tela (`?livro=ID`), como na Home.
  """
  use WormboxdWeb, :controller

  alias Wormboxd.{Catalogo, Estantes}
  alias WormboxdWeb.ModalLivro

  def lendo_agora(conn, params) do
    usuario = conn.assigns.current_scope.usuario

    mostrar(conn, params,
      titulo: "Lendo Agora",
      livros: Estantes.livros_por_status(usuario.id, :lendo),
      vazio:
        "Você ainda não está lendo nenhum livro. Abra um livro e marque \"Lendo\" para ele aparecer aqui."
    )
  end

  def recomendados(conn, params) do
    usuario = conn.assigns.current_scope.usuario

    mostrar(conn, params,
      titulo: "Recomendados",
      livros: Catalogo.recomendados(usuario.id, nil),
      vazio:
        "Todos os livros do catálogo já estão na sua estante. Não há recomendações por enquanto."
    )
  end

  # As duas prateleiras usam o mesmo template (prateleira_html/show.html.heex)
  defp mostrar(conn, params, prateleira) do
    modal = [caminho: ModalLivro.caminho(conn), modal: ModalLivro.carregar(conn, params)]
    render(conn, :show, [page_title: prateleira[:titulo]] ++ prateleira ++ modal)
  end
end
