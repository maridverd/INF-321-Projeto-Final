defmodule Wormboxd.Repo.Migrations.CreateLivros do
  use Ecto.Migration

  def change do
    create table(:livros) do
      add :titulo, :string, null: false
      add :sinopse, :text
      # caminho do arquivo da capa
      add :capa, :string
      # ano da primeira publicação
      add :ano, :integer
      add :paginas, :integer
      # RESTRICT: o banco não deixa apagar um autor que ainda tem livros
      add :autor_id, references(:autores, on_delete: :restrict), null: false

      timestamps(type: :utc_datetime)
    end

    create index(:livros, [:autor_id])
    create constraint(:livros, :paginas_positivas, check: "paginas IS NULL OR paginas > 0")
  end
end
