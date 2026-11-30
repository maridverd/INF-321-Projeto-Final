defmodule WormboxdWeb.ModalLivro do
  @moduledoc """
  O modal do livro (BookModal.jsx) abre em várias telas: Home, Perfil, Pesquisa
  e a própria página do livro. No React era um `useState`; aqui é a URL:

      /perfil                     -> sem modal
      /perfil?livro=3             -> modal no modo "detalhes"
      /perfil?livro=3&avaliar=1   -> modal no modo "avaliar"

  O controller de cada tela chama `carregar/3` e passa o resultado para o
  template, que mostra `<.book_modal :if={@modal} {@modal} />`.
  """
  import Phoenix.Component, only: [to_form: 2]

  alias Wormboxd.{Avaliacoes, Catalogo, Estantes}
  alias Wormboxd.Avaliacoes.Avaliacao

  @doc "A URL da tela atual sem o modal (os cards somam ?livro=ID nela)."
  def caminho(conn), do: montar(conn.request_path, sem_modal(conn.query_params))

  @doc """
  Os dados do modal, ou nil se a URL não pede modal.
  Opções: `link_pagina: false` esconde o \"Ver página do livro\".
  """
  def carregar(conn, params, opts \\ []) do
    case params do
      %{"livro" => id} ->
        livro = Catalogo.get_livro!(id)
        usuario = conn.assigns.current_scope.usuario
        avaliacao = Avaliacoes.get_avaliacao(usuario.id, livro.id)
        base = sem_modal(conn.query_params)
        com_livro = Map.put(base, "livro", livro.id)

        %{
          livro: livro,
          avaliacao: avaliacao,
          item: Estantes.get_item(usuario.id, livro.id),
          modo: if(params["avaliar"], do: :avaliar, else: :detalhes),
          form: to_form(Avaliacoes.change_avaliacao(avaliacao || %Avaliacao{}), as: :avaliacao),
          fechar: montar(conn.request_path, base),
          detalhes_href: montar(conn.request_path, com_livro),
          avaliar_href: montar(conn.request_path, Map.put(com_livro, "avaliar", "1")),
          link_pagina: Keyword.get(opts, :link_pagina, true)
        }

      _ ->
        nil
    end
  end

  @doc """
  Só aceita caminhos do próprio site (\"/perfil?livro=3\"), nunca
  \"//outro-site.com\". Usado pelos controllers que redirecionam para `voltar`.
  """
  def destino_seguro("/" <> _ = caminho, _padrao) do
    if String.starts_with?(caminho, "//"), do: "/", else: caminho
  end

  def destino_seguro(_, padrao), do: padrao

  defp sem_modal(query), do: Map.drop(query, ["livro", "avaliar"])

  defp montar(caminho, query) when map_size(query) == 0, do: caminho
  defp montar(caminho, query), do: caminho <> "?" <> URI.encode_query(query)
end
