defmodule Wormboxd.Amizades.Amizade do

  use Ecto.Schema
  import Ecto.Changeset

  schema "amizades" do
    field :status, Ecto.Enum, values: [:pendente, :aceita], default: :pendente

    belongs_to :solicitante, Wormboxd.Contas.Usuario, foreign_key: :solicitante_id
    belongs_to :destinatario, Wormboxd.Contas.Usuario, foreign_key: :destinatario_id

    timestamps(type: :utc_datetime)
  end

  def changeset(amizade, attrs) do
    amizade
    |> cast(attrs, [:status])
    |> validate_required([:status])
    |> unique_constraint([:solicitante_id, :destinatario_id],
      message: "Você já mandou um pedido para essa pessoa."
    )
    |> check_constraint(:destinatario_id,
      name: :nao_amigo_de_si_mesmo
    )
    |> assoc_constraint(:destinatario)
  end
end
