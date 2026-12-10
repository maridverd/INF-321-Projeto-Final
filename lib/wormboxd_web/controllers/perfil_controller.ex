defmodule WormboxdWeb.PerfilController do
  @moduledoc """
  Perfil (Perfil.jsx): dados, estatísticas, lendo agora, lidos, avaliações e quero ler.

      /perfil             -> o próprio perfil (com "Editar perfil" e progresso de leitura)
      /perfil/anabeatriz  -> o perfil de outra pessoa, só leitura, com o botão de amizade

  As duas ações montam a página com a mesma função (`mostrar/4`) e o mesmo template.
  """
  use WormboxdWeb, :controller

  alias Wormboxd.{Amizades, Avaliacoes, Contas, Estantes}
  alias WormboxdWeb.ModalLivro

  def show(conn, params) do
    mostrar(conn, params, conn.assigns.current_scope.usuario, true)
  end

  def outro(conn, %{"username" => username} = params) do
    eu = conn.assigns.current_scope.usuario

    case Contas.get_usuario_by_username(username) do
      nil ->
        conn
        |> put_flash(:error, "Usuário não encontrado.")
        |> redirect(to: ~p"/amigos")

      # o próprio username cai no perfil editável
      %{id: id} when id == eu.id ->
        redirect(conn, to: ~p"/perfil")

      usuario ->
        mostrar(conn, params, usuario, false)
    end
  end

  defp mostrar(conn, params, usuario, proprio?) do
    eu = conn.assigns.current_scope.usuario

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

    # nil (sem amizade), :enviado, :recebido ou :amigos; no próprio perfil não se usa
    amizade =
      if proprio?, do: nil, else: Map.get(Amizades.status_com(eu.id, [usuario.id]), usuario.id)

    render(conn, :show,
      page_title: if(proprio?, do: "Perfil", else: usuario.nome),
      usuario: usuario,
      proprio: proprio?,
      amizade: amizade,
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
