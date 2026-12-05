defmodule Wormboxd.Amizades do
  import Ecto.Query, warn: false

  alias Wormboxd.Repo
  alias Wormboxd.{Atualizacoes, Notificacoes}
  alias Wormboxd.Amizades.Amizade

  def list_amizades() do
    Repo.all(Amizade)
  end

  def get_amizade!(id) do
    Repo.get!(Amizade, id)
  end

  def create_amizade(solicitante_id, destinatario_id) do
    %Amizade{solicitante_id: solicitante_id, destinatario_id: destinatario_id}
    |> Amizade.changeset(%{})
    |> Repo.insert()
    |> case do
      {:ok, amizade} ->
        Notificacoes.criar(destinatario_id, solicitante_id, :pedido_amizade)
        Atualizacoes.avisar([solicitante_id, destinatario_id], :amizades)
        {:ok, amizade}

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  def delete_amizade(%Amizade{} = amizade) do
    Repo.delete(amizade)
  end

  def pedidos_recebidos(usuario_id) do
    from(a in Amizade,
      where: a.destinatario_id == ^usuario_id and a.status == :pendente,
      order_by: [desc: a.inserted_at],
      preload: :solicitante
    )
    |> Repo.all()
  end

  def listar_amigos(usuario_id) do
    from(a in Amizade,
      where:
        a.status == :aceita and
          (a.solicitante_id == ^usuario_id or a.destinatario_id == ^usuario_id),
      preload: [:solicitante, :destinatario]
    )
    |> Repo.all()
    |> Enum.map(fn a ->
      if a.solicitante_id == usuario_id, do: a.destinatario, else: a.solicitante
    end)
  end

  def aceitar(usuario_id, solicitante_id) do
    case Repo.get_by(Amizade,
           solicitante_id: solicitante_id,
           destinatario_id: usuario_id,
           status: :pendente
         ) do
      nil ->
        {:error, :nao_encontrado}

      amizade ->
        amizade
        |> Ecto.Changeset.change(status: :aceita)
        |> Repo.update()
        |> case do
          {:ok, amizade} ->
            Notificacoes.criar(solicitante_id, usuario_id, :amizade_aceita)
            Atualizacoes.avisar([solicitante_id, usuario_id], :amizades)
            {:ok, amizade}

          error ->
            error
        end
    end
  end

  def remover(usuario_id, solicitante_id) do
    resultado =
      from(a in Amizade,
        where:
          (a.solicitante_id == ^usuario_id and a.destinatario_id == ^solicitante_id) or
            (a.solicitante_id == ^solicitante_id and a.destinatario_id == ^usuario_id)
      )
      |> Repo.delete_all()

    # os dois lados: quem desfez e quem foi desfeito
    Atualizacoes.avisar([usuario_id, solicitante_id], :amizades)
    resultado
  end

  def status_com(_usuario_id, []), do: %{}

  def status_com(usuario_id, outros_ids) do
    from(a in Amizade,
      where:
        (a.solicitante_id == ^usuario_id and a.destinatario_id in ^outros_ids) or
          (a.destinatario_id == ^usuario_id and a.solicitante_id in ^outros_ids)
    )
    |> Repo.all()
    |> Map.new(fn a ->
      cond do
        a.status == :aceita -> {outro(a, usuario_id), :amigos}
        a.solicitante_id == usuario_id -> {a.destinatario_id, :enviado}
        true -> {a.solicitante_id, :recebido}
      end
    end)
  end

  defp outro(a, usuario_id),
    do: if(a.solicitante_id == usuario_id, do: a.destinatario_id, else: a.solicitante_id)
end
