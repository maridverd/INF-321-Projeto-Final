defmodule WormboxdWeb.HomeController do
  @moduledoc "Home (Home.jsx): prateleiras Lendo Agora e Recomendados + modal do livro."
  use WormboxdWeb, :controller

  alias Wormboxd.{Catalogo, Estantes}
  alias WormboxdWeb.ModalLivro

  # Quantos livros cada prateleira mostra na Home; o resto fica no "Ver todos"
  @limite 10

  def index(conn, params) do
    usuario = conn.assigns.current_scope.usuario

    render(conn, :index,
      page_title: "Início",
      lendo_agora: Estantes.livros_por_status(usuario.id, :lendo, @limite),
      recomendados: Catalogo.recomendados(usuario.id, @limite),
      caminho: ModalLivro.caminho(conn),
      modal: ModalLivro.carregar(conn, params)
    )
  end
end
