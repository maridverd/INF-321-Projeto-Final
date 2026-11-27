defmodule Wormboxd.Repo.Migrations.CreateAutores do
  use Ecto.Migration

  def change do
    create table(:autores) do
      # vai na URL: /autores/clarice-lispector
      add :slug, :string, null: false
      add :nome, :string, null: false
      add :foto, :string
      add :ocupacao, :string
      add :nascimento, :date
      add :local, :string
      add :falecimento, :date
      add :bio, :text

      timestamps(type: :utc_datetime)
    end

    create unique_index(:autores, [:nome])
    create unique_index(:autores, [:slug])
  end
end
