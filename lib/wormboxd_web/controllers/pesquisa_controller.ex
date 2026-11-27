defmodule WormboxdWeb.PesquisaController do
  @moduledoc """
  Pesquisa (Pesquisa.jsx): /pesquisa?q=...&genero=...
  Sem texto nem gênero mostra os gêneros, as buscas recentes e as sugestões.
  """
  use WormboxdWeb, :controller

  alias Wormboxd.Catalogo
  alias WormboxdWeb.ModalLivro

  def index(conn, params) do
    usuario = conn.assigns.current_scope.usuario
    q = String.trim(params["q"] || "")
    genero = if params["genero"] in [nil, ""], do: nil, else: params["genero"]
    buscando = q != "" or genero != nil

    render(conn, :index,
      page_title: "Pesquisa",
      q: q,
      genero: genero,
      generos: Enum.map(Catalogo.list_generos(), & &1.nome),
      buscando: buscando,
      resultados: if(buscando, do: Catalogo.buscar_livros(q, genero), else: []),
      sugestoes: if(buscando, do: [], else: Catalogo.recomendados(usuario.id)),
      caminho: ModalLivro.caminho(conn),
      modal: ModalLivro.carregar(conn, params)
    )
  end
end
