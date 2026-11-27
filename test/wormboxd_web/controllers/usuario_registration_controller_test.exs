defmodule WormboxdWeb.UsuarioRegistrationControllerTest do
  use WormboxdWeb.ConnCase, async: true

  import Wormboxd.ContasFixtures

  describe "GET /usuarios/register" do
    test "renders registration page", %{conn: conn} do
      conn = get(conn, ~p"/usuarios/register")
      response = html_response(conn, 200)
      assert response =~ "Register"
      assert response =~ ~p"/usuarios/log-in"
      assert response =~ ~p"/usuarios/register"
    end

    test "redirects if already logged in", %{conn: conn} do
      conn = conn |> log_in_usuario(usuario_fixture()) |> get(~p"/usuarios/register")

      assert redirected_to(conn) == ~p"/"
    end
  end

  describe "POST /usuarios/register" do
    @tag :capture_log
    test "creates account but does not log in", %{conn: conn} do
      email = unique_usuario_email()

      conn =
        post(conn, ~p"/usuarios/register", %{
          "usuario" => valid_usuario_attributes(email: email)
        })

      refute get_session(conn, :usuario_token)
      assert redirected_to(conn) == ~p"/usuarios/log-in"

      assert conn.assigns.flash["info"] =~
               ~r/An email was sent to .*, please access it to confirm your account/
    end

    test "render errors for invalid data", %{conn: conn} do
      conn =
        post(conn, ~p"/usuarios/register", %{
          "usuario" => %{"email" => "with spaces"}
        })

      response = html_response(conn, 200)
      assert response =~ "Register"
      assert response =~ "must have the @ sign and no spaces"
    end
  end
end
