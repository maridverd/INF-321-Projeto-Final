defmodule WormboxdWeb.NotificacaoController do
  use WormboxdWeb, :controller
  alias Wormboxd.Notificacoes

  def index(conn, _paramms) do
    usuario = conn.assigns.current_scope.usuario

    notificacoes = Notificacoes.listar(usuario.id)

    # separa em "Novas" e "Anteriores" para a página mostrar em dois grupos
    {novas, anteriores} = Enum.split_with(notificacoes, &(&1.status == :nao_lido))

    render(conn, :index,
      page_title: "Notificações",
      notificacoes: notificacoes,
      novas: novas,
      anteriores: anteriores
    )
  end

  def update(conn, _paramms) do
    usuario = conn.assigns.current_scope.usuario

    Notificacoes.marcar_todas(usuario.id)

    voltar =
      case get_req_header(conn, "referer") do
        [url | _] -> URI.parse(url).path || ~p"/notificacoes"
        [] -> ~p"/notificacoes"
      end

    conn
    |> put_flash(:info, "Todas as notificações foram marcadas como lidas.")
    |> redirect(to: voltar)
  end

  def show(conn, %{"id" => id}) do
    usuario = conn.assigns.current_scope.usuario

    notificacao = Notificacoes.get_notificacao!(usuario.id, id)
    Notificacoes.marcar_como_lida(usuario.id, notificacao.id)

    redirect(conn, to: WormboxdWeb.Componentes.notificacao_destino(notificacao))
  end
end
