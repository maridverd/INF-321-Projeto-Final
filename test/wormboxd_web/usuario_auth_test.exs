defmodule WormboxdWeb.UsuarioAuthTest do
  use WormboxdWeb.ConnCase, async: true

  alias Wormboxd.Contas
  alias Wormboxd.Contas.Scope
  alias WormboxdWeb.UsuarioAuth

  import Wormboxd.ContasFixtures

  @remember_me_cookie "_wormboxd_web_usuario_remember_me"
  @remember_me_cookie_max_age 60 * 60 * 24 * 14

  setup %{conn: conn} do
    conn =
      conn
      |> Map.replace!(:secret_key_base, WormboxdWeb.Endpoint.config(:secret_key_base))
      |> init_test_session(%{})

    %{usuario: %{usuario_fixture() | authenticated_at: DateTime.utc_now(:second)}, conn: conn}
  end

  describe "log_in_usuario/3" do
    test "stores the usuario token in the session", %{conn: conn, usuario: usuario} do
      conn = UsuarioAuth.log_in_usuario(conn, usuario)
      assert token = get_session(conn, :usuario_token)
      assert redirected_to(conn) == ~p"/"
      assert Contas.get_usuario_by_session_token(token)
    end

    test "clears everything previously stored in the session", %{conn: conn, usuario: usuario} do
      conn = conn |> put_session(:to_be_removed, "value") |> UsuarioAuth.log_in_usuario(usuario)
      refute get_session(conn, :to_be_removed)
    end

    test "keeps session when re-authenticating", %{conn: conn, usuario: usuario} do
      conn =
        conn
        |> assign(:current_scope, Scope.for_usuario(usuario))
        |> put_session(:to_be_removed, "value")
        |> UsuarioAuth.log_in_usuario(usuario)

      assert get_session(conn, :to_be_removed)
    end

    test "clears session when usuario does not match when re-authenticating", %{
      conn: conn,
      usuario: usuario
    } do
      other_usuario = usuario_fixture()

      conn =
        conn
        |> assign(:current_scope, Scope.for_usuario(other_usuario))
        |> put_session(:to_be_removed, "value")
        |> UsuarioAuth.log_in_usuario(usuario)

      refute get_session(conn, :to_be_removed)
    end

    test "redirects to the configured path", %{conn: conn, usuario: usuario} do
      conn =
        conn |> put_session(:usuario_return_to, "/hello") |> UsuarioAuth.log_in_usuario(usuario)

      assert redirected_to(conn) == "/hello"
    end

    test "clears the return-to path from the session after logging in", %{
      conn: conn,
      usuario: usuario
    } do
      conn =
        conn
        |> assign(:current_scope, Scope.for_usuario(usuario))
        |> put_session(:usuario_return_to, "/hello")
        |> UsuarioAuth.log_in_usuario(usuario)

      assert redirected_to(conn) == "/hello"
      refute get_session(conn, :usuario_return_to)
    end

    test "writes a cookie if remember_me is configured", %{conn: conn, usuario: usuario} do
      conn =
        conn |> fetch_cookies() |> UsuarioAuth.log_in_usuario(usuario, %{"remember_me" => "true"})

      assert get_session(conn, :usuario_token) == conn.cookies[@remember_me_cookie]
      assert get_session(conn, :usuario_remember_me) == true

      assert %{value: signed_token, max_age: max_age} = conn.resp_cookies[@remember_me_cookie]
      assert signed_token != get_session(conn, :usuario_token)
      assert max_age == @remember_me_cookie_max_age
    end

    test "writes a cookie if remember_me was set in previous session", %{
      conn: conn,
      usuario: usuario
    } do
      conn =
        conn |> fetch_cookies() |> UsuarioAuth.log_in_usuario(usuario, %{"remember_me" => "true"})

      assert get_session(conn, :usuario_token) == conn.cookies[@remember_me_cookie]
      assert get_session(conn, :usuario_remember_me) == true

      conn =
        conn
        |> recycle()
        |> Map.replace!(:secret_key_base, WormboxdWeb.Endpoint.config(:secret_key_base))
        |> fetch_cookies()
        |> init_test_session(%{usuario_remember_me: true})

      # the conn is already logged in and has the remember_me cookie set,
      # now we log in again and even without explicitly setting remember_me,
      # the cookie should be set again
      conn = conn |> UsuarioAuth.log_in_usuario(usuario, %{})
      assert %{value: signed_token, max_age: max_age} = conn.resp_cookies[@remember_me_cookie]
      assert signed_token != get_session(conn, :usuario_token)
      assert max_age == @remember_me_cookie_max_age
      assert get_session(conn, :usuario_remember_me) == true
    end
  end

  describe "logout_usuario/1" do
    test "erases session and cookies", %{conn: conn, usuario: usuario} do
      usuario_token = Contas.generate_usuario_session_token(usuario)

      conn =
        conn
        |> put_session(:usuario_token, usuario_token)
        |> put_req_cookie(@remember_me_cookie, usuario_token)
        |> fetch_cookies()
        |> UsuarioAuth.log_out_usuario()

      refute get_session(conn, :usuario_token)
      refute conn.cookies[@remember_me_cookie]
      assert %{max_age: 0} = conn.resp_cookies[@remember_me_cookie]
      assert redirected_to(conn) == ~p"/"
      refute Contas.get_usuario_by_session_token(usuario_token)
    end

    test "works even if usuario is already logged out", %{conn: conn} do
      conn = conn |> fetch_cookies() |> UsuarioAuth.log_out_usuario()
      refute get_session(conn, :usuario_token)
      assert %{max_age: 0} = conn.resp_cookies[@remember_me_cookie]
      assert redirected_to(conn) == ~p"/"
    end
  end

  describe "fetch_current_scope_for_usuario/2" do
    test "authenticates usuario from session", %{conn: conn, usuario: usuario} do
      usuario_token = Contas.generate_usuario_session_token(usuario)

      conn =
        conn
        |> put_session(:usuario_token, usuario_token)
        |> UsuarioAuth.fetch_current_scope_for_usuario([])

      assert conn.assigns.current_scope.usuario.id == usuario.id
      assert conn.assigns.current_scope.usuario.authenticated_at == usuario.authenticated_at
      assert get_session(conn, :usuario_token) == usuario_token
    end

    test "authenticates usuario from cookies", %{conn: conn, usuario: usuario} do
      logged_in_conn =
        conn |> fetch_cookies() |> UsuarioAuth.log_in_usuario(usuario, %{"remember_me" => "true"})

      usuario_token = logged_in_conn.cookies[@remember_me_cookie]
      %{value: signed_token} = logged_in_conn.resp_cookies[@remember_me_cookie]

      conn =
        conn
        |> put_req_cookie(@remember_me_cookie, signed_token)
        |> UsuarioAuth.fetch_current_scope_for_usuario([])

      assert conn.assigns.current_scope.usuario.id == usuario.id
      assert conn.assigns.current_scope.usuario.authenticated_at == usuario.authenticated_at
      assert get_session(conn, :usuario_token) == usuario_token
      assert get_session(conn, :usuario_remember_me)
    end

    test "does not authenticate if data is missing", %{conn: conn, usuario: usuario} do
      _ = Contas.generate_usuario_session_token(usuario)
      conn = UsuarioAuth.fetch_current_scope_for_usuario(conn, [])
      refute get_session(conn, :usuario_token)
      refute conn.assigns.current_scope
    end

    test "reissues a new token after a few days and refreshes cookie", %{
      conn: conn,
      usuario: usuario
    } do
      logged_in_conn =
        conn |> fetch_cookies() |> UsuarioAuth.log_in_usuario(usuario, %{"remember_me" => "true"})

      token = logged_in_conn.cookies[@remember_me_cookie]
      %{value: signed_token} = logged_in_conn.resp_cookies[@remember_me_cookie]

      offset_usuario_token(token, -10, :day)
      {usuario, _} = Contas.get_usuario_by_session_token(token)

      conn =
        conn
        |> put_session(:usuario_token, token)
        |> put_session(:usuario_remember_me, true)
        |> put_req_cookie(@remember_me_cookie, signed_token)
        |> UsuarioAuth.fetch_current_scope_for_usuario([])

      assert conn.assigns.current_scope.usuario.id == usuario.id
      assert conn.assigns.current_scope.usuario.authenticated_at == usuario.authenticated_at
      assert new_token = get_session(conn, :usuario_token)
      assert new_token != token
      assert %{value: new_signed_token, max_age: max_age} = conn.resp_cookies[@remember_me_cookie]
      assert new_signed_token != signed_token
      assert max_age == @remember_me_cookie_max_age
    end
  end

  describe "require_sudo_mode/2" do
    test "allows usuarios that have authenticated in the last 10 minutes", %{
      conn: conn,
      usuario: usuario
    } do
      conn =
        conn
        |> fetch_flash()
        |> assign(:current_scope, Scope.for_usuario(usuario))
        |> UsuarioAuth.require_sudo_mode([])

      refute conn.halted
      refute conn.status
    end

    test "redirects when authentication is too old", %{conn: conn, usuario: usuario} do
      eleven_minutes_ago = DateTime.utc_now(:second) |> DateTime.add(-11, :minute)
      usuario = %{usuario | authenticated_at: eleven_minutes_ago}
      usuario_token = Contas.generate_usuario_session_token(usuario)
      {usuario, token_inserted_at} = Contas.get_usuario_by_session_token(usuario_token)
      assert DateTime.compare(token_inserted_at, usuario.authenticated_at) == :gt

      conn =
        conn
        |> fetch_flash()
        |> assign(:current_scope, Scope.for_usuario(usuario))
        |> UsuarioAuth.require_sudo_mode([])

      assert redirected_to(conn) == ~p"/usuarios/log-in"

      assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
               "You must re-authenticate to access this page."
    end
  end

  describe "redirect_if_usuario_is_authenticated/2" do
    setup %{conn: conn} do
      %{conn: UsuarioAuth.fetch_current_scope_for_usuario(conn, [])}
    end

    test "redirects if usuario is authenticated", %{conn: conn, usuario: usuario} do
      conn =
        conn
        |> assign(:current_scope, Scope.for_usuario(usuario))
        |> UsuarioAuth.redirect_if_usuario_is_authenticated([])

      assert conn.halted
      assert redirected_to(conn) == ~p"/"
    end

    test "does not redirect if usuario is not authenticated", %{conn: conn} do
      conn = UsuarioAuth.redirect_if_usuario_is_authenticated(conn, [])
      refute conn.halted
      refute conn.status
    end
  end

  describe "require_authenticated_usuario/2" do
    setup %{conn: conn} do
      %{conn: UsuarioAuth.fetch_current_scope_for_usuario(conn, [])}
    end

    test "redirects if usuario is not authenticated", %{conn: conn} do
      conn = conn |> fetch_flash() |> UsuarioAuth.require_authenticated_usuario([])
      assert conn.halted

      assert redirected_to(conn) == ~p"/usuarios/log-in"

      assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
               "You must log in to access this page."
    end

    test "stores the path to redirect to on GET", %{conn: conn} do
      halted_conn =
        %{conn | path_info: ["foo"], query_string: ""}
        |> fetch_flash()
        |> UsuarioAuth.require_authenticated_usuario([])

      assert halted_conn.halted
      assert get_session(halted_conn, :usuario_return_to) == "/foo"

      halted_conn =
        %{conn | path_info: ["foo"], query_string: "bar=baz"}
        |> fetch_flash()
        |> UsuarioAuth.require_authenticated_usuario([])

      assert halted_conn.halted
      assert get_session(halted_conn, :usuario_return_to) == "/foo?bar=baz"

      halted_conn =
        %{conn | path_info: ["foo"], query_string: "bar", method: "POST"}
        |> fetch_flash()
        |> UsuarioAuth.require_authenticated_usuario([])

      assert halted_conn.halted
      refute get_session(halted_conn, :usuario_return_to)
    end

    test "does not redirect if usuario is authenticated", %{conn: conn, usuario: usuario} do
      conn =
        conn
        |> assign(:current_scope, Scope.for_usuario(usuario))
        |> UsuarioAuth.require_authenticated_usuario([])

      refute conn.halted
      refute conn.status
    end
  end
end
