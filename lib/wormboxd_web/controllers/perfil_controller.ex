defmodule WormboxdWeb.PerfilController do
  @moduledoc "Perfil (Perfil.jsx): dados, estatísticas, lendo agora, lidos, avaliações e quero ler."
  use WormboxdWeb, :controller

  alias Wormboxd.{Avaliacoes, Estantes}
  alias WormboxdWeb.ModalLivro

  def show(conn, params) do
    usuario = conn.assigns.current_scope.usuario

    lendo = Estantes.itens_por_status(usuario.id, :lendo)
    ids_em_leitura = MapSet.new(lendo, & &1.livro_id)
    avaliacoes = Avaliacoes.avaliacoes_do_usuario(usuario.id)
    quero_ler = Estantes.livros_por_status(usuario.id, :quero_ler)

    # Como no React: quem avaliou um livro (que não está em leitura) já leu
    lidos =
      (Estantes.livros_por_status(usuario.id, :lido) ++
         for(a <- avaliacoes, not MapSet.member?(ids_em_leitura, a.livro_id), do: a.livro))
      |> Enum.uniq_by(& &1.id)

    media =
      if avaliacoes != [],
        do: Enum.sum(Enum.map(avaliacoes, & &1.nota)) / length(avaliacoes)

    render(conn, :show,
      page_title: "Perfil",
      usuario: usuario,
      lendo: lendo,
      lidos: lidos,
      avaliacoes: avaliacoes,
      quero_ler: quero_ler,
      estatisticas: [
        {"Livros lidos", length(lidos)},
        {"Avaliações", length(avaliacoes)},
        {"Nota média", WormboxdWeb.Componentes.media_br(media)},
        {"Quero ler", length(quero_ler)}
      ],
      caminho: ModalLivro.caminho(conn),
      modal: ModalLivro.carregar(conn, params)
    )
  end
end
