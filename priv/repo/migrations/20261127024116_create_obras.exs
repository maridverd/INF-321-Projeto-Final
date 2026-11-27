defmodule Wormboxd.Repo.Migrations.CreateObras do
  use Ecto.Migration

  # Outras obras do autor que NÃO estão no catálogo (só título e ano)
  def change do
    create table(:obras) do
      add :titulo, :string, null: false
      add :ano, :integer
      add :autor_id, references(:autores, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:obras, [:autor_id])
  end
end
