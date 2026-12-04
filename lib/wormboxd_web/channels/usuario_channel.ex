defmodule WormboxdWeb.UsuarioChannel do
  @moduledoc """
  Canal "usuario:ID": recebe os avisos da `Wormboxd.Atualizacoes` e repassa ao
  navegador como o evento "atualizacao" com o assunto (`%{assunto: "amizades"}`).
  """
  use Phoenix.Channel

  # Só entra no próprio canal: o id do tópico tem que ser o do token do socket
  @impl true
  def join("usuario:" <> id, _params, socket) do
    if id == to_string(socket.assigns.usuario_id) do
      {:ok, socket}
    else
      {:error, %{motivo: "não autorizado"}}
    end
  end

  # Ao entrar no tópico, o canal fica inscrito nele no PubSub; o aviso da
  # Atualizacoes chega aqui como mensagem e é empurrado para o navegador.
  @impl true
  def handle_info({:atualizacao, assunto}, socket) do
    push(socket, "atualizacao", %{assunto: to_string(assunto)})
    {:noreply, socket}
  end
end
