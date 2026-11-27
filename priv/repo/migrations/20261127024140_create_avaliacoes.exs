defmodule Wormboxd.Repo.Migrations.CreateAvaliacoes do
  use Ecto.Migration

  def change do
    create table(:avaliacoes) do
      add :nota, :float, null: false
      add :resenha, :text
      add :usuario_id, references(:usuarios, on_delete: :delete_all), null: false
      add :livro_id, references(:livros, on_delete: :delete_all), null: false

      # a "data" do React é o inserted_at / updated_at
      timestamps(type: :utc_datetime)
    end

    # cada usuário avalia um livro uma vez só (editar = atualizar a mesma linha)
    create unique_index(:avaliacoes, [:usuario_id, :livro_id])
    create index(:avaliacoes, [:livro_id])

    # nota de 0,5 a 5, de meia em meia
    create constraint(:avaliacoes, :nota_valida,
             check: "nota >= 0.5 AND nota <= 5 AND nota * 2 = floor(nota * 2)"
           )
  end
end
