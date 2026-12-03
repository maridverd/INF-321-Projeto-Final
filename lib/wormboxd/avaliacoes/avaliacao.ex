defmodule Wormboxd.Avaliacoes.Avaliacao do
  use Ecto.Schema
  import Ecto.Changeset

  schema "avaliacoes" do
    field :nota, :float
    field :resenha, :string

    belongs_to :usuario, Wormboxd.Contas.Usuario
    belongs_to :livro, Wormboxd.Catalogo.Livro

    # a "data" do React é o inserted_at / updated_at
    timestamps(type: :utc_datetime)
  end

  # 0,5 · 1 · 1,5 · ... · 5
  @notas Enum.map(1..10, &(&1 / 2))

  # usuario_id e livro_id não vêm do formulário: o contexto define antes do changeset
  @doc false
  def changeset(avaliacao, attrs) do
    avaliacao
    |> cast(attrs, [:nota, :resenha])
    |> validate_required([:nota], message: "Escolha uma nota.")
    |> validate_inclusion(:nota, @notas, message: "A nota vai de 0,5 a 5, de meia em meia.")
    |> validate_length(:resenha,
      max: 1000,
      message: "A resenha pode ter no máximo 1000 caracteres."
    )
    |> check_constraint(:nota,
      name: :nota_valida,
      message: "A nota vai de 0,5 a 5, de meia em meia."
    )
    |> unique_constraint([:usuario_id, :livro_id], message: "Você já avaliou esse livro.")
  end
end
