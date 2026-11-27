defmodule WormboxdWeb.HomeController do
  @moduledoc "Home (Home.jsx): prateleiras Lendo Agora e Recomendados + modal do livro."
  use WormboxdWeb, :controller

  alias Wormboxd.{Catalogo, Estantes}
  alias WormboxdWeb.ModalLivro

  def index(conn, params) do
    usuario = conn.assigns.current_scope.usuario

    render(conn, :index,
      page_title: "Início",
      lendo_agora: Estantes.livros_por_status(usuario.id, :lendo),
      recomendados: Catalogo.recomendados(usuario.id),
      caminho: ModalLivro.caminho(conn),
      modal: ModalLivro.carregar(conn, params)
    )
  end
end
