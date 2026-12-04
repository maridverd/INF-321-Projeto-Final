defmodule Wormboxd.Notificacoes.Notificacao do
  @moduledoc """
  Uma notificação para `usuario`, causada por `ator` (e, em alguns tipos, sobre um `livro`).
  A frase não fica no banco: o template monta a partir do `tipo`.
  """
  use Ecto.Schema
  import Ecto.Changeset

  # Para criar um tipo novo, basta acrescentar o átomo aqui (o banco não tem CHECK no tipo)
  @tipos [:pedido_amizade, :amizade_aceita, :amigo_terminou_livro]

  schema "notificacoes" do
    field :tipo, Ecto.Enum, values: @tipos
    field :status, Ecto.Enum, values: [:nao_lido, :lido], default: :nao_lido

    belongs_to :usuario, Wormboxd.Contas.Usuario
    belongs_to :ator, Wormboxd.Contas.Usuario, foreign_key: :ator_id
    belongs_to :livro, Wormboxd.Catalogo.Livro

    timestamps(type: :utc_datetime)
  end

  def tipos, do: @tipos

  # usuario_id, ator_id e livro_id não vêm de formulário: o contexto define antes
  @doc false
  def changeset(notificacao, attrs) do
    notificacao
    |> cast(attrs, [:tipo, :status])
    |> validate_required([:tipo, :status])
    |> check_constraint(:status, name: :status_valido)
    |> assoc_constraint(:usuario)
    |> assoc_constraint(:ator)
  end
end
