defmodule Wormboxd.Catalogo.Autor do
  use Ecto.Schema
  import Ecto.Changeset

  schema "autores" do
    # vai na URL: /autores/clarice-lispector
    field :slug, :string
    field :nome, :string
    field :foto, :string
    field :ocupacao, :string
    field :nascimento, :date
    field :local, :string
    field :falecimento, :date
    field :bio, :string

    has_many :livros, Wormboxd.Catalogo.Livro
    has_many :obras, Wormboxd.Catalogo.Obra, preload_order: [asc: :ano]

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(autor, attrs) do
    autor
    |> cast(attrs, [:slug, :nome, :foto, :ocupacao, :nascimento, :local, :falecimento, :bio])
    |> validate_required([:nome], message: "Informe o nome do autor.")
    |> gerar_slug()
    |> validate_format(:slug, ~r/^[a-z0-9]+(-[a-z0-9]+)*$/,
      message: "Use letras minúsculas, números e hífens."
    )
    |> unique_constraint(:nome, message: "Esse autor já está cadastrado.")
    |> unique_constraint(:slug, message: "Já existe um autor com esse endereço.")
  end

  # Sem slug informado, gera a partir do nome: "Clarice Lispector" -> "clarice-lispector"
  defp gerar_slug(changeset) do
    case {get_field(changeset, :slug), get_field(changeset, :nome)} do
      {nil, nome} when is_binary(nome) -> put_change(changeset, :slug, slugify(nome))
      _ -> changeset
    end
  end

  def slugify(texto) do
    texto
    # separa as letras dos acentos ("ç" -> "c" + "¸") e tira os acentos
    |> :unicode.characters_to_nfd_binary()
    |> String.replace(~r/\p{Mn}/u, "")
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]+/, "-")
    |> String.trim("-")
  end
end
