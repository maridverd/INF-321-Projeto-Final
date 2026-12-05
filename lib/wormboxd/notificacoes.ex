defmodule Wormboxd.Notificacoes do
  @moduledoc """
  Notificações do sino: criar (chamado pelos outros contextos quando algo acontece),
  listar, contar as não lidas e marcar como lidas.
  """
  import Ecto.Query, warn: false

  alias Wormboxd.Repo
  alias Wormboxd.{Amizades, Atualizacoes}
  alias Wormboxd.Notificacoes.Notificacao

  @doc """
  Cria uma notificação para `usuario_id`, causada por `ator_id`.

      criar(marina.id, ana.id, :pedido_amizade)
      criar(marina.id, ana.id, :amigo_terminou_livro, livro.id)
  """
  def criar(usuario_id, ator_id, tipo, livro_id \\ nil) do
    %Notificacao{usuario_id: usuario_id, ator_id: ator_id, livro_id: livro_id}
    |> Notificacao.changeset(%{tipo: tipo})
    |> Repo.insert()
    |> case do
      {:ok, notificacao} ->
        Atualizacoes.avisar(usuario_id, :notificacoes)
        {:ok, notificacao}

      error ->
        error
    end
  end

  @doc """
  Uma notificação para cada amigo de `ator_id`, num INSERT só.
  Ex.: `notificar_amigos(ana.id, :amigo_terminou_livro, livro.id)`.
  Retorna `{quantidade_inserida, nil}`.
  """
  def notificar_amigos(ator_id, tipo, livro_id \\ nil) do
    # insert_all não preenche os timestamps nem passa pelo changeset
    agora = agora()

    amigos_ids = Enum.map(Amizades.listar_amigos(ator_id), & &1.id)

    linhas =
      for amigo_id <- amigos_ids do
        %{
          usuario_id: amigo_id,
          ator_id: ator_id,
          livro_id: livro_id,
          tipo: tipo,
          status: :nao_lido,
          inserted_at: agora,
          updated_at: agora
        }
      end

    if linhas == [] do
      {0, nil}
    else
      resultado = Repo.insert_all(Notificacao, linhas)
      Atualizacoes.avisar(amigos_ids, :notificacoes)
      resultado
    end
  end

  @doc "As notificações de `usuario_id`, mais recentes primeiro, com ator e livro carregados."
  def listar(usuario_id, limite \\ 30) do
    from(n in Notificacao,
      where: n.usuario_id == ^usuario_id,
      order_by: [desc: n.inserted_at, desc: n.id],
      limit: ^limite,
      preload: [:ator, :livro]
    )
    |> Repo.all()
  end

  @doc "Quantas notificações não lidas `usuario_id` tem (o número do sino)."
  def contar_nao_lidas(usuario_id) do
    from(n in Notificacao,
      where: n.usuario_id == ^usuario_id and n.status == :nao_lido,
      select: count(n.id)
    )
    |> Repo.one()
  end

  @doc """
  Marca uma notificação como lida. O filtro por `usuario_id` garante que
  ninguém marca a notificação de outra pessoa. Retorna `{quantidade, nil}`.
  """
  def marcar_como_lida(usuario_id, notificacao_id) do
    resultado =
      from(n in Notificacao, where: n.id == ^notificacao_id and n.usuario_id == ^usuario_id)
      |> Repo.update_all(set: [status: :lido, updated_at: agora()])

    # as outras abas abertas da mesma pessoa também tiram o destaque
    Atualizacoes.avisar(usuario_id, :notificacoes)
    resultado
  end

  @doc "Marca todas as não lidas de `usuario_id` como lidas."
  def marcar_todas(usuario_id) do
    resultado =
      from(n in Notificacao, where: n.usuario_id == ^usuario_id and n.status == :nao_lido)
      |> Repo.update_all(set: [status: :lido, updated_at: agora()])

    Atualizacoes.avisar(usuario_id, :notificacoes)
    resultado
  end

  def get_notificacao!(usuario_id, id) do
    Repo.get_by!(Notificacao, id: id, usuario_id: usuario_id)
  end

  defp agora, do: DateTime.utc_now() |> DateTime.truncate(:second)
end
