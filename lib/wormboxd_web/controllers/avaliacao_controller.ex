defmodule WormboxdWeb.AvaliacaoController do
  @moduledoc """
  Salva a avaliação feita no modal (o onAvaliar do BookModal.jsx). O modal
  manda `voltar`: a tela de onde veio, para onde a pessoa volta depois.
  """
  use WormboxdWeb, :controller

  alias Wormboxd.{Avaliacoes, Catalogo}
  alias WormboxdWeb.ModalLivro

  def salvar(conn, %{"id" => id} = params) do
    livro = Catalogo.get_livro!(id)
    usuario = conn.assigns.current_scope.usuario
    voltar = ModalLivro.destino_seguro(params["voltar"], ~p"/livros/#{livro.id}")

    case Avaliacoes.salvar_avaliacao(usuario.id, livro.id, Map.get(params, "avaliacao", %{})) do
      {:ok, _avaliacao} ->
        redirect(conn, to: voltar)

      {:error, changeset} ->
        {mensagem, _} =
          changeset.errors |> Keyword.values() |> List.first({"Não foi possível salvar.", []})

        conn
        |> put_flash(:error, mensagem)
        |> redirect(
          to: voltar <> if(String.contains?(voltar, "?"), do: "&", else: "?") <> "avaliar=1"
        )
    end
  end
end
