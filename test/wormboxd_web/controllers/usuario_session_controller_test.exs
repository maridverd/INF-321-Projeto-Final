defmodule WormboxdWeb.UsuarioSessionControllerTest do
  use WormboxdWeb.ConnCase, async: true

  import Wormboxd.ContasFixtures
  alias Wormboxd.Contas

  setup do
    %{unconfirmed_usuario: unconfirmed_usuario_fixture(), usuario: usuario_fixture()}
  end

  describe "GET /usuarios/log-in" do
    test "renders login page", %{conn: conn} do
      conn = get(conn, ~p"/usuarios/log-in")
      response = html_response(conn, 200)
      assert response =~ "Log in"
      assert response =~ ~p"/usuarios/register"
      assert response =~ "Log in with email"
    end

    test "renders login page with email filled in (sudo mode)", %{conn: conn, usuario: usuario} do
      html =
        conn
        |> log_in_usuario(usuario)
        |> get(~p"/usuarios/log-in")
        |> html_response(200)

      assert html =~ "You need to reauthenticate"
      refute html =~ "Register"
      assert html =~ "Log in with email"

      assert html =~
               ~s(<input type="email" name="usuario[email]" id="login_form_magic_email" value="#{usuario.email}")
    end

    test "renders login page (email + password)", %{conn: conn} do
      conn = get(conn, ~p"/usuarios/log-in?mode=password")
      response = html_response(conn, 200)
      assert response =~ "Log in"
      assert response =~ ~p"/usuarios/register"
      assert response =~ "Log in with email"
    end
  end

  describe "GET /usuarios/log-in/:token" do
    test "renders confirmation page for unconfirmed usuario", %{
      conn: conn,
      unconfirmed_usuario: usuario
    } do
      token =
        extract_usuario_token(fn url ->
          Contas.deliver_login_instructions(usuario, url)
        end)

      conn = get(conn, ~p"/usuarios/log-in/#{token}")
      assert html_response(conn, 200) =~ "Confirm and stay logged in"
    end

    test "renders login page for confirmed usuario", %{conn: conn, usuario: usuario} do
      token =
        extract_usuario_token(fn url ->
          Contas.deliver_login_instructions(usuario, url)
        end)

      conn = get(conn, ~p"/usuarios/log-in/#{token}")
      html = html_response(conn, 200)
      refute html =~ "Confirm my account"
      assert html =~ "Log in"
    end

    test "raises error for invalid token", %{conn: conn} do
      conn = get(conn, ~p"/usuarios/log-in/invalid-token")
      assert redirected_to(conn) == ~p"/usuarios/log-in"

      assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
               "Magic link is invalid or it has expired."
    end
  end

  describe "POST /usuarios/log-in - email and password" do
    test "logs the usuario in", %{conn: conn, usuario: usuario} do
      usuario = set_password(usuario)

      conn =
        post(conn, ~p"/usuarios/log-in", %{
          "usuario" => %{"email" => usuario.email, "password" => valid_usuario_password()}
        })

      assert get_session(conn, :usuario_token)
      assert redirected_to(conn) == ~p"/"

      # Now do a logged in request and assert on the menu
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)
      assert response =~ usuario.email
      assert response =~ ~p"/usuarios/settings"
      assert response =~ ~p"/usuarios/log-out"
    end

    test "logs the usuario in with remember me", %{conn: conn, usuario: usuario} do
      usuario = set_password(usuario)

      conn =
        post(conn, ~p"/usuarios/log-in", %{
          "usuario" => %{
            "email" => usuario.email,
            "password" => valid_usuario_password(),
            "remember_me" => "true"
          }
        })

      assert conn.resp_cookies["_wormboxd_web_usuario_remember_me"]
      assert redirected_to(conn) == ~p"/"
    end

    test "logs the usuario in with return to", %{conn: conn, usuario: usuario} do
      usuario = set_password(usuario)

      conn =
        conn
        |> init_test_session(usuario_return_to: "/foo/bar")
        |> post(~p"/usuarios/log-in", %{
          "usuario" => %{
            "email" => usuario.email,
            "password" => valid_usuario_password()
          }
        })

      assert redirected_to(conn) == "/foo/bar"
      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "Welcome back!"
    end

    test "emits error message with invalid credentials", %{conn: conn, usuario: usuario} do
      conn =
        post(conn, ~p"/usuarios/log-in?mode=password", %{
          "usuario" => %{"email" => usuario.email, "password" => "invalid_password"}
        })

      response = html_response(conn, 200)
      assert response =~ "Log in"
      assert response =~ "Invalid email or password"
    end
  end

  describe "POST /usuarios/log-in - magic link" do
    test "sends magic link email when usuario exists", %{conn: conn, usuario: usuario} do
      conn =
        post(conn, ~p"/usuarios/log-in", %{
          "usuario" => %{"email" => usuario.email}
        })

      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "If your email is in our system"
      assert Wormboxd.Repo.get_by!(Contas.UsuarioToken, usuario_id: usuario.id).context == "login"
    end

    test "logs the usuario in", %{conn: conn, usuario: usuario} do
      {token, _hashed_token} = generate_usuario_magic_link_token(usuario)

      conn =
        post(conn, ~p"/usuarios/log-in", %{
          "usuario" => %{"token" => token}
        })

      assert get_session(conn, :usuario_token)
      assert redirected_to(conn) == ~p"/"

      # Now do a logged in request and assert on the menu
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)
      assert response =~ usuario.email
      assert response =~ ~p"/usuarios/settings"
      assert response =~ ~p"/usuarios/log-out"
    end

    test "confirms unconfirmed usuario", %{conn: conn, unconfirmed_usuario: usuario} do
      {token, _hashed_token} = generate_usuario_magic_link_token(usuario)
      refute usuario.confirmed_at

      conn =
        post(conn, ~p"/usuarios/log-in", %{
          "usuario" => %{"token" => token},
          "_action" => "confirmed"
        })

      assert get_session(conn, :usuario_token)
      assert redirected_to(conn) == ~p"/"
      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "Usuario confirmed successfully."

      assert Contas.get_usuario!(usuario.id).confirmed_at

      # Now do a logged in request and assert on the menu
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)
      assert response =~ usuario.email
      assert response =~ ~p"/usuarios/settings"
      assert response =~ ~p"/usuarios/log-out"
    end

    test "emits error message when magic link is invalid", %{conn: conn} do
      conn =
        post(conn, ~p"/usuarios/log-in", %{
          "usuario" => %{"token" => "invalid"}
        })

      assert html_response(conn, 200) =~ "The link is invalid or it has expired."
    end
  end

  describe "DELETE /usuarios/log-out" do
    test "logs the usuario out", %{conn: conn, usuario: usuario} do
      conn = conn |> log_in_usuario(usuario) |> delete(~p"/usuarios/log-out")
      assert redirected_to(conn) == ~p"/"
      refute get_session(conn, :usuario_token)
      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "Logged out successfully"
    end

    test "succeeds even if the usuario is not logged in", %{conn: conn} do
      conn = delete(conn, ~p"/usuarios/log-out")
      assert redirected_to(conn) == ~p"/"
      refute get_session(conn, :usuario_token)
      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "Logged out successfully"
    end
  end
end
