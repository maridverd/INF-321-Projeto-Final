defmodule WormboxdWeb.UsuarioSettingsController do
  use WormboxdWeb, :controller

  alias Wormboxd.Contas
  alias WormboxdWeb.UsuarioAuth

  import WormboxdWeb.UsuarioAuth, only: [require_sudo_mode: 2]

  plug :require_sudo_mode
  plug :assign_email_and_password_changesets

  def edit(conn, _params) do
    render(conn, :edit)
  end

  def update(conn, %{"action" => "update_email"} = params) do
    %{"usuario" => usuario_params} = params
    usuario = conn.assigns.current_scope.usuario

    case Contas.change_usuario_email(usuario, usuario_params) do
      %{valid?: true} = changeset ->
        Contas.deliver_usuario_update_email_instructions(
          Ecto.Changeset.apply_action!(changeset, :insert),
          usuario.email,
          &url(~p"/usuarios/settings/confirm-email/#{&1}")
        )

        conn
        |> put_flash(
          :info,
          "Enviamos um link para o novo e-mail. Abra-o para confirmar a troca."
        )
        |> redirect(to: ~p"/usuarios/settings")

      changeset ->
        render(conn, :edit, email_changeset: %{changeset | action: :insert})
    end
  end

  def update(conn, %{"action" => "update_password"} = params) do
    %{"usuario" => usuario_params} = params
    usuario = conn.assigns.current_scope.usuario

    case Contas.update_usuario_password(usuario, usuario_params) do
      {:ok, {usuario, _}} ->
        conn
        |> put_flash(:info, "Senha atualizada.")
        |> put_session(:usuario_return_to, ~p"/usuarios/settings")
        |> UsuarioAuth.log_in_usuario(usuario)

      {:error, changeset} ->
        render(conn, :edit, password_changeset: changeset)
    end
  end

  def confirm_email(conn, %{"token" => token}) do
    case Contas.update_usuario_email(conn.assigns.current_scope.usuario, token) do
      {:ok, _usuario} ->
        conn
        |> put_flash(:info, "E-mail trocado.")
        |> redirect(to: ~p"/usuarios/settings")

      {:error, _} ->
        conn
        |> put_flash(:error, "O link de troca de e-mail é inválido ou expirou.")
        |> redirect(to: ~p"/usuarios/settings")
    end
  end

  defp assign_email_and_password_changesets(conn, _opts) do
    usuario = conn.assigns.current_scope.usuario

    conn
    |> assign(:email_changeset, Contas.change_usuario_email(usuario))
    |> assign(:password_changeset, Contas.change_usuario_password(usuario))
  end
end
