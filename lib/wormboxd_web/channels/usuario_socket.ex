defmodule WormboxdWeb.UsuarioSocket do
  @moduledoc """
  A conexão WebSocket de cada aba (registrada no endpoint em "/socket").

  O navegador manda um token assinado (gerado no root.html.heex). Se o token for
  válido, a conexão fica marcada com o id do usuário; sem token válido, recusa.
  """
  use Phoenix.Socket

  channel "usuario:*", WormboxdWeb.UsuarioChannel

  # o token vale por 2 semanas (o mesmo tempo do "lembrar de mim")
  @max_age 14 * 24 * 60 * 60

  @impl true
  def connect(%{"token" => token}, socket, _connect_info) do
    case Phoenix.Token.verify(socket, "usuario socket", token, max_age: @max_age) do
      {:ok, usuario_id} -> {:ok, assign(socket, :usuario_id, usuario_id)}
      {:error, _} -> :error
    end
  end

  def connect(_params, _socket, _connect_info), do: :error

  @impl true
  def id(socket), do: "usuario_socket:#{socket.assigns.usuario_id}"
end
