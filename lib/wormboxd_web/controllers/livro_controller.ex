defmodule WormboxdWeb.LivroController do
  @moduledoc "Página do livro (Livro.jsx)."
  use WormboxdWeb, :controller

  alias Wormboxd.{Avaliacoes, Catalogo, Estantes}
  alias WormboxdWeb.ModalLivro

  def show(conn, %{"id" => id} = params) do
    usuario = conn.assigns.current_scope.usuario
    livro = Catalogo.get_livro!(id)

    # resenhas: a sua primeiro (no template), depois as da comunidade
    {minhas, comunidade} =
      livro.id
      |> Avaliacoes.avaliacoes_do_livro()
      |> Enum.split_with(&(&1.usuario_id == usuario.id))

    render(conn, :show,
      page_title: livro.titulo,
      livro: livro,
      resumo: Catalogo.resumo_notas(livro.id),
      minha_avaliacao: List.first(minhas),
      item_estante: Estantes.get_item(usuario.id, livro.id),
      resenhas: comunidade,
      mais_do_autor: Catalogo.livros_do_autor(livro.autor_id, livro.id),
      # "★ Avaliar" abre o modal direto no modo avaliar, sem o link "Ver página do livro"
      avaliar_href: "/livros/#{livro.id}?livro=#{livro.id}&avaliar=1",
      modal: ModalLivro.carregar(conn, params, link_pagina: false)
    )
  end
end
