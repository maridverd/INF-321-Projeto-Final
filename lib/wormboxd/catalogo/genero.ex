defmodule Wormboxd.Catalogo.Genero do
  use Ecto.Schema
  import Ecto.Changeset

  schema "generos" do
    field :nome, :string

    many_to_many :livros, Wormboxd.Catalogo.Livro, join_through: "livro_generos"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(genero, attrs) do
    genero
    |> cast(attrs, [:nome])
    |> validate_required([:nome])
    |> unique_constraint(:nome)
  end
end
