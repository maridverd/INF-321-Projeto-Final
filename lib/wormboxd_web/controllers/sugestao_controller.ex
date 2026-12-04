defmodule WormboxdWeb.SugestaoController do
  @moduledoc """
  GET /pesquisa/sugestoes?q=dom → só o HTML do painel de sugestões da barra de
  pesquisa (capa + título dos livros mais próximos), sem o layout da página.
  O app.js coloca esse HTML embaixo da barra enquanto a pessoa digita.
  """
  use WormboxdWeb, :controller

  alias Wormboxd.Catalogo

  def index(conn, params) do
    q = String.trim(params["q"] || "")

    conn
    # é um pedaço de página: sem <html>, <head> etc. do root layout
    |> put_root_layout(false)
    |> render(:index, q: q, livros: Catalogo.sugerir_livros(q))
  end
end
