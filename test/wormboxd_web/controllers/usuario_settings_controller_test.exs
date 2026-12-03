defmodule WormboxdWeb.UsuarioSettingsControllerTest do
  use WormboxdWeb.ConnCase, async: true

  alias Wormboxd.Contas
  import Wormboxd.ContasFixtures

  setup :register_and_log_in_usuario

  describe "GET /usuarios/settings" do
    test "renders settings page", %{conn: conn} do
      conn = get(conn, ~p"/usuarios/settings")
      response = html_response(conn, 200)
      assert response =~ "Settings"
    end

    test "redirects if usuario is not logged in" do
      conn = build_conn()
      conn = get(conn, ~p"/usuarios/settings")
      assert redirected_to(conn) == ~p"/usuarios/log-in"
    end

    @tag token_authenticated_at: DateTime.add(DateTime.utc_now(:second), -11, :minute)
    test "redirects if usuario is not in sudo mode", %{conn: conn} do
      conn = get(conn, ~p"/usuarios/settings")
      assert redirected_to(conn) == ~p"/usuarios/log-in"

      assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
               "You must re-authenticate to access this page."
    end
  end

  describe "PUT /usuarios/settings (change password form)" do
    test "updates the usuario password and resets tokens", %{conn: conn, usuario: usuario} do
      new_password_conn =
        put(conn, ~p"/usuarios/settings", %{
          "action" => "update_password",
          "usuario" => %{
            "password" => "new valid password",
            "password_confirmation" => "new valid password"
          }
        })

      assert redirected_to(new_password_conn) == ~p"/usuarios/settings"

      assert get_session(new_password_conn, :usuario_token) != get_session(conn, :usuario_token)

      assert Phoenix.Flash.get(new_password_conn.assigns.flash, :info) =~
               "Password updated successfully"

      assert Contas.get_usuario_by_email_and_password(usuario.email, "new valid password")
    end

    test "does not update password on invalid data", %{conn: conn} do
      old_password_conn =
        put(conn, ~p"/usuarios/settings", %{
          "action" => "update_password",
          "usuario" => %{
            "password" => "too short",
            "password_confirmation" => "does not match"
          }
        })

      response = html_response(old_password_conn, 200)
      assert response =~ "Settings"
      assert response =~ "should be at least 12 character(s)"
      assert response =~ "does not match password"

      assert get_session(old_password_conn, :usuario_token) == get_session(conn, :usuario_token)
    end
  end

  describe "PUT /usuarios/settings (change email form)" do
    @tag :capture_log
    test "updates the usuario email", %{conn: conn, usuario: usuario} do
      conn =
        put(conn, ~p"/usuarios/settings", %{
          "action" => "update_email",
          "usuario" => %{"email" => unique_usuario_email()}
        })

      assert redirected_to(conn) == ~p"/usuarios/settings"

      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~
               "A link to confirm your email"

      assert Contas.get_usuario_by_email(usuario.email)
    end

    test "does not update email on invalid data", %{conn: conn} do
      conn =
        put(conn, ~p"/usuarios/settings", %{
          "action" => "update_email",
          "usuario" => %{"email" => "with spaces"}
        })

      response = html_response(conn, 200)
      assert response =~ "Settings"
      assert response =~ "must have the @ sign and no spaces"
    end
  end

  describe "GET /usuarios/settings/confirm-email/:token" do
    setup %{usuario: usuario} do
      email = unique_usuario_email()

      token =
        extract_usuario_token(fn url ->
          Contas.deliver_usuario_update_email_instructions(
            %{usuario | email: email},
            usuario.email,
            url
          )
        end)

      %{token: token, email: email}
    end

    test "updates the usuario email once", %{
      conn: conn,
      usuario: usuario,
      token: token,
      email: email
    } do
      conn = get(conn, ~p"/usuarios/settings/confirm-email/#{token}")
      assert redirected_to(conn) == ~p"/usuarios/settings"

      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~
               "Email changed successfully"

      refute Contas.get_usuario_by_email(usuario.email)
      assert Contas.get_usuario_by_email(email)

      conn = get(conn, ~p"/usuarios/settings/confirm-email/#{token}")

      assert redirected_to(conn) == ~p"/usuarios/settings"

      assert Phoenix.Flash.get(conn.assigns.flash, :error) =~
               "Email change link is invalid or it has expired"
    end

    test "does not update email with invalid token", %{conn: conn, usuario: usuario} do
      conn = get(conn, ~p"/usuarios/settings/confirm-email/oops")
      assert redirected_to(conn) == ~p"/usuarios/settings"

      assert Phoenix.Flash.get(conn.assigns.flash, :error) =~
               "Email change link is invalid or it has expired"

      assert Contas.get_usuario_by_email(usuario.email)
    end

    test "redirects if usuario is not logged in", %{token: token} do
      conn = build_conn()
      conn = get(conn, ~p"/usuarios/settings/confirm-email/#{token}")
      assert redirected_to(conn) == ~p"/usuarios/log-in"
    end
  end
end
