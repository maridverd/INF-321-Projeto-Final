defmodule Wormboxd.Catalogo.Livro do
  use Ecto.Schema
  import Ecto.Changeset

  schema "livros" do
    field :titulo, :string
    field :sinopse, :string
    # caminho do arquivo da capa (ex. /uploads/capas/3.jpg)
    field :capa, :string
    # ano da primeira publicação
    field :ano, :integer
    field :paginas, :integer

    belongs_to :autor, Wormboxd.Catalogo.Autor
    has_many :avaliacoes, Wormboxd.Avaliacoes.Avaliacao

    many_to_many :generos, Wormboxd.Catalogo.Genero,
      join_through: "livro_generos",
      on_replace: :delete,
      preload_order: [asc: :nome]

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(livro, attrs) do
    livro
    |> cast(attrs, [:titulo, :sinopse, :capa, :ano, :paginas, :autor_id])
    |> validate_required([:titulo], message: "Informe o título.")
    |> validate_required([:autor_id], message: "Escolha o autor.")
    |> validate_number(:paginas, greater_than: 0, message: "Informe um número de páginas válido.")
    |> check_constraint(:paginas, name: :paginas_positivas)
    |> assoc_constraint(:autor)
  end
end
