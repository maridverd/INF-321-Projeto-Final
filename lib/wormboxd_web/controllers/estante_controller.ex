defmodule WormboxdWeb.EstanteController do
  @moduledoc """
  Estante do usuário: colocar o livro em "Lendo", "Lido" ou "Quero ler",
  tirar da estante e atualizar o progresso de leitura.

  Os formulários mandam `voltar`: a tela de onde a pessoa veio, para
  onde ela volta depois (igual ao AvaliacaoController).
  """
  use WormboxdWeb, :controller

  alias Wormboxd.{Catalogo, Estantes}
  alias WormboxdWeb.ModalLivro

  # POST /livros/:id/estante  (status = lendo | lido | quero_ler)
  def salvar(conn, %{"id" => id} = params) do
    usuario = conn.assigns.current_scope.usuario
    livro = Catalogo.get_livro!(id)
    voltar = ModalLivro.destino_seguro(params["voltar"], ~p"/livros/#{livro.id}")

    # O status chega como texto ("lendo"). O Ecto.Enum do schema converte
    # sozinho e recusa valores inválidos, então não precisa de String.to_atom.
    case Estantes.definir_status(usuario.id, livro.id, %{status: params["status"]}) do
      {:ok, item} ->
        conn
        |> put_flash(:info, mensagem_status(item.status))
        |> redirect(to: voltar)

      {:error, _changeset} ->
        conn
        |> put_flash(:error, "Não foi possível atualizar a sua estante.")
        |> redirect(to: voltar)
    end
  end

  # DELETE /livros/:id/estante
  def remover(conn, %{"id" => id} = params) do
    usuario = conn.assigns.current_scope.usuario
    livro = Catalogo.get_livro!(id)
    voltar = ModalLivro.destino_seguro(params["voltar"], ~p"/livros/#{livro.id}")

    Estantes.remover(usuario.id, livro.id)

    conn
    |> put_flash(:info, "Livro removido da sua estante.")
    |> redirect(to: voltar)
  end

  # PUT /livros/:id/progresso  (progresso = 0 a 100)
  def progresso(conn, %{"id" => id} = params) do
    usuario = conn.assigns.current_scope.usuario
    livro = Catalogo.get_livro!(id)
    voltar = ModalLivro.destino_seguro(params["voltar"], ~p"/perfil")

    # Só dá para atualizar o progresso de um livro que está em "Lendo"
    case Estantes.get_item(usuario.id, livro.id) do
      %{status: :lendo} = item ->
        case Estantes.update_item_estante(item, %{progresso: params["progresso"]}) do
          {:ok, _item} ->
            conn
            |> put_flash(:info, "Progresso atualizado.")
            |> redirect(to: voltar)

          {:error, _changeset} ->
            conn
            |> put_flash(:error, "O progresso precisa ser um número de 0 a 100.")
            |> redirect(to: voltar)
        end

      _ ->
        conn
        |> put_flash(:error, "Esse livro não está em \"Lendo\".")
        |> redirect(to: voltar)
    end
  end

  defp mensagem_status(:lendo), do: "Livro colocado em \"Lendo\"."
  defp mensagem_status(:lido), do: "Livro marcado como lido."
  defp mensagem_status(:quero_ler), do: "Livro colocado em \"Quero ler\"."
end
