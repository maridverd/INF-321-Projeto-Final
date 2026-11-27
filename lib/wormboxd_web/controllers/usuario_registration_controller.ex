defmodule WormboxdWeb.UsuarioRegistrationController do
  use WormboxdWeb, :controller

  alias Wormboxd.Contas
  alias Wormboxd.Contas.Usuario
  alias WormboxdWeb.UsuarioAuth

  def new(conn, _params) do
    changeset = Contas.change_usuario_registration(%Usuario{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"usuario" => usuario_params}) do
    case Contas.register_usuario(usuario_params) do
      {:ok, usuario} ->
        # Como no React: depois de cadastrar, a pessoa já entra no app
        conn
        |> put_flash(:info, "Conta criada! Boas-vindas ao wormboxd.")
        |> UsuarioAuth.log_in_usuario(usuario, %{"remember_me" => "true"})

      {:error, %Ecto.Changeset{} = changeset} ->
        # a senha não volta para o formulário
        render(conn, :new, changeset: Ecto.Changeset.delete_change(changeset, :password))
    end
  end
end
