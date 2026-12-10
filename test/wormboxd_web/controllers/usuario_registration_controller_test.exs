defmodule WormboxdWeb.UsuarioRegistrationControllerTest do
  use WormboxdWeb.ConnCase, async: true

  import Wormboxd.ContasFixtures

  describe "GET /usuarios/register" do
    test "renders registration page", %{conn: conn} do
      conn = get(conn, ~p"/usuarios/register")
      response = html_response(conn, 200)
      assert response =~ "Cadastrar"
      assert response =~ ~p"/usuarios/log-in"
      assert response =~ ~p"/usuarios/register"
    end

    test "redirects if already logged in", %{conn: conn} do
      conn = conn |> log_in_usuario(usuario_fixture()) |> get(~p"/usuarios/register")

      assert redirected_to(conn) == ~p"/"
    end
  end

  describe "POST /usuarios/register" do
    # O grupo mudou o fluxo gerado pelo phx.gen.auth: como no React, quem se
    # cadastra já entra no app, em vez de esperar o e-mail de confirmação.
    @tag :capture_log
    test "cria a conta e já entra no app", %{conn: conn} do
      email = unique_usuario_email()

      conn =
        post(conn, ~p"/usuarios/register", %{
          "usuario" => valid_usuario_attributes(email: email)
        })

      assert get_session(conn, :usuario_token)
      assert redirected_to(conn) == ~p"/"
      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "Conta criada!"
      assert Wormboxd.Contas.get_usuario_by_email(email)
    end

    test "render errors for invalid data", %{conn: conn} do
      conn =
        post(conn, ~p"/usuarios/register", %{
          "usuario" => %{"email" => "with spaces"}
        })

      response = html_response(conn, 200)
      assert response =~ "Cadastrar"
      assert response =~ "E-mail inválido."
    end
  end
end
