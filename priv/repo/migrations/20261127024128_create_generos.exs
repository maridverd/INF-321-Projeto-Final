defmodule Wormboxd.Repo.Migrations.CreateGeneros do
  use Ecto.Migration

  def change do
    create table(:generos) do
      add :nome, :string, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:generos, [:nome])
  end
end
