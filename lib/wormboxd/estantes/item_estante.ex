defmodule Wormboxd.Estantes.ItemEstante do
  @moduledoc "Um livro na estante de um usuário: lendo, lido ou quero ler."
  use Ecto.Schema
  import Ecto.Changeset

  schema "estante" do
    field :status, Ecto.Enum, values: [:lendo, :lido, :quero_ler]
    # 0 a 100, opcional
    field :progresso, :integer

    belongs_to :usuario, Wormboxd.Contas.Usuario
    belongs_to :livro, Wormboxd.Catalogo.Livro

    timestamps(type: :utc_datetime)
  end

  # usuario_id e livro_id não vêm do formulário: o contexto define antes do changeset
  @doc false
  def changeset(item, attrs) do
    item
    |> cast(attrs, [:status, :progresso])
    |> validate_required([:status])
    |> validate_number(:progresso,
      greater_than_or_equal_to: 0,
      less_than_or_equal_to: 100,
      message: "O progresso vai de 0 a 100%."
    )
    |> check_constraint(:progresso, name: :progresso_valido)
    |> unique_constraint([:usuario_id, :livro_id], message: "Esse livro já está na sua estante.")
    |> assoc_constraint(:livro)
  end
end
