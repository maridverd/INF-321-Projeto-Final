defmodule Wormboxd.Catalogo.Obra do
  @moduledoc "Outra obra do autor que não está no catálogo (seção \"Outras obras\")."
  use Ecto.Schema
  import Ecto.Changeset

  schema "obras" do
    field :titulo, :string
    field :ano, :integer

    belongs_to :autor, Wormboxd.Catalogo.Autor

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(obra, attrs) do
    obra
    |> cast(attrs, [:titulo, :ano, :autor_id])
    |> validate_required([:titulo, :autor_id])
    |> assoc_constraint(:autor)
  end
end
