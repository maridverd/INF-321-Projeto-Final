defmodule WormboxdWeb.AmizadeController do
  @moduledoc "Amigos: tela /amigos (pedidos, amigos e busca de usuários) e os botões de pedir, aceitar e remover."
  use WormboxdWeb, :controller

  alias Wormboxd.{Amizades, Contas}

  # GET /amigos  e  GET /amigos?q=ana  (busca de usuários)
  def index(conn, params) do
    usuario = conn.assigns.current_scope.usuario
    q = String.trim(params["q"] || "")

    resultados = if q == "", do: [], else: Contas.buscar_usuarios(q, usuario.id)

    render(conn, :index,
      page_title: "Amigos",
      q: q,
      resultados: resultados,
      status: Amizades.status_com(usuario.id, Enum.map(resultados, & &1.id)),
      amigos: Amizades.listar_amigos(usuario.id),
      pedidos: Amizades.pedidos_recebidos(usuario.id)
    )
  end

  # POST /usuarios/:usuario_id/amizade  (pedir)
  def create(conn, %{"usuario_id" => id} = params) do
    usuario = conn.assigns.current_scope.usuario

    case Amizades.create_amizade(usuario.id, String.to_integer(id)) do
      {:ok, _} -> voltar(conn, params, :info, "Pedido de amizade enviado.")
      {:error, _} -> voltar(conn, params, :error, "Não foi possível enviar o pedido.")
    end
  end

  # PUT /usuarios/:usuario_id/amizade  (aceitar)
  def update(conn, %{"usuario_id" => id} = params) do
    usuario = conn.assigns.current_scope.usuario

    case Amizades.aceitar(usuario.id, String.to_integer(id)) do
      {:ok, _} -> voltar(conn, params, :info, "Pedido aceito.")
      {:error, _} -> voltar(conn, params, :error, "Pedido não encontrado.")
    end
  end

  # DELETE /usuarios/:usuario_id/amizade  (recusar, cancelar ou desfazer)
  def delete(conn, %{"usuario_id" => id} = params) do
    usuario = conn.assigns.current_scope.usuario
    Amizades.remover(usuario.id, String.to_integer(id))
    voltar(conn, params, :info, "Amizade removida.")
  end

  # Volta para /amigos mantendo a busca, se o formulário mandou o "q"
  defp voltar(conn, params, tipo, mensagem) do
    destino =
      case params["q"] do
        q when is_binary(q) and q != "" -> ~p"/amigos?#{[q: q]}"
        _ -> ~p"/amigos"
      end

    conn
    |> put_flash(tipo, mensagem)
    |> redirect(to: destino)
  end
end
