defmodule WormboxdWeb.UsuarioSessionController do
  use WormboxdWeb, :controller

  alias Wormboxd.Contas
  alias WormboxdWeb.UsuarioAuth

  def new(conn, _params) do
    email = get_in(conn.assigns, [:current_scope, Access.key(:usuario), Access.key(:email)])
    form = Phoenix.Component.to_form(%{"email" => email}, as: "usuario")

    render(conn, :new, form: form)
  end

  # magic link login
  def create(conn, %{"usuario" => %{"token" => token} = usuario_params} = params) do
    info =
      case params do
        %{"_action" => "confirmed"} -> "Conta confirmada!"
        _ -> "Que bom ver você de volta!"
      end

    case Contas.login_usuario_by_magic_link(token) do
      {:ok, {usuario, _expired_tokens}} ->
        conn
        |> put_flash(:info, info)
        |> UsuarioAuth.log_in_usuario(usuario, usuario_params)

      {:error, :not_found} ->
        conn
        |> put_flash(:error, "O link é inválido ou expirou.")
        |> render(:new, form: Phoenix.Component.to_form(%{}, as: "usuario"))
    end
  end

  # email + password login
  def create(conn, %{"usuario" => %{"email" => email, "password" => password} = usuario_params}) do
    if usuario = Contas.get_usuario_by_email_and_password(email, password) do
      conn
      |> put_flash(:info, "Que bom ver você de volta!")
      |> UsuarioAuth.log_in_usuario(usuario, usuario_params)
    else
      form = Phoenix.Component.to_form(usuario_params, as: "usuario")

      # In order to prevent user enumeration attacks, don't disclose whether the email is registered.
      conn
      |> put_flash(:error, "E-mail ou senha incorretos.")
      |> render(:new, form: form)
    end
  end

  # magic link request
  def create(conn, %{"usuario" => %{"email" => email}}) do
    if usuario = Contas.get_usuario_by_email(email) do
      Contas.deliver_login_instructions(
        usuario,
        &url(~p"/usuarios/log-in/#{&1}")
      )
    end

    info =
      "Se o seu e-mail estiver cadastrado, você vai receber um link de acesso em instantes."

    conn
    |> put_flash(:info, info)
    |> redirect(to: ~p"/usuarios/log-in")
  end

  def confirm(conn, %{"token" => token}) do
    if usuario = Contas.get_usuario_by_magic_link_token(token) do
      form = Phoenix.Component.to_form(%{"token" => token}, as: "usuario")

      conn
      |> assign(:usuario, usuario)
      |> assign(:form, form)
      |> render(:confirm)
    else
      conn
      |> put_flash(:error, "O link de acesso é inválido ou expirou.")
      |> redirect(to: ~p"/usuarios/log-in")
    end
  end

  def delete(conn, _params) do
    conn
    |> put_flash(:info, "Você saiu da sua conta.")
    |> UsuarioAuth.log_out_usuario()
  end
end
