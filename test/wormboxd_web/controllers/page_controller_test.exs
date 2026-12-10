defmodule WormboxdWeb.PageControllerTest do
  use WormboxdWeb.ConnCase, async: true

  import Wormboxd.ContasFixtures

  test "sem login, a raiz manda para a tela de login", %{conn: conn} do
    conn = get(conn, ~p"/")

    assert redirected_to(conn) == ~p"/usuarios/log-in"
  end

  test "com login, a raiz abre a Home com as prateleiras", %{conn: conn} do
    conn = conn |> log_in_usuario(usuario_fixture()) |> get(~p"/")
    html = html_response(conn, 200)

    assert html =~ "Lendo Agora"
    assert html =~ "Recomendados"
  end
end
