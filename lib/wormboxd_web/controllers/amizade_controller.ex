defmodule WormboxdWeb.AmizadeController do
  @moduledoc "Amigos: tela /amigos (pedidos, amigos e busca de usuários) e os botões de pedir, aceitar e remover."
  use WormboxdWeb, :controller

  alias Wormboxd.{Amizades, Contas}

  # GET /amigos  e  GET /amigos?q=ana  (busca de usuários)
  def index(conn, params) do
    usuario = conn.assigns.current_scope.usuario
    {q, resultados, status} = buscar(usuario, params)

    render(conn, :index,
      page_title: "Amigos",
      q: q,
      resultados: resultados,
      status: status,
      amigos: Amizades.listar_amigos(usuario.id),
      pedidos: Amizades.pedidos_recebidos(usuario.id)
    )
  end

  # GET /amigos/sugestoes?q=ana → só a lista de usuários encontrados (sem o layout
  # da página). O app.js troca esse pedaço da tela enquanto a pessoa digita.
  def sugestoes(conn, params) do
    usuario = conn.assigns.current_scope.usuario
    {q, resultados, status} = buscar(usuario, params)

    conn
    # é um pedaço de página: sem <html>, <head> etc. do root layout
    |> put_root_layout(false)
    |> render(:resultados, q: q, resultados: resultados, status: status)
  end

  # Busca usada pelas duas ações: os usuários que casam com o texto e, para cada
  # um, se já existe amizade ou pedido (para o botão certo aparecer).
  defp buscar(usuario, params) do
    q = String.trim(params["q"] || "")
    resultados = if q == "", do: [], else: Contas.buscar_usuarios(q, usuario.id)

    {q, resultados, Amizades.status_com(usuario.id, Enum.map(resultados, & &1.id))}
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

  # Para onde voltar depois do botão:
  # - "voltar" (o botão do perfil da pessoa manda a URL do perfil), só se for do próprio site;
  # - senão /amigos, mantendo a busca se o formulário mandou o "q".
  defp voltar(conn, params, tipo, mensagem) do
    destino =
      case params do
        %{"voltar" => caminho} ->
          WormboxdWeb.ModalLivro.destino_seguro(caminho, ~p"/amigos")

        %{"q" => q} when is_binary(q) and q != "" ->
          ~p"/amigos?#{[q: q]}"

        _ ->
          ~p"/amigos"
      end

    conn
    |> put_flash(tipo, mensagem)
    |> redirect(to: destino)
  end
end
