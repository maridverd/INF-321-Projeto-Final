defmodule Wormboxd.Repo.Migrations.CreateLivroGeneros do
  use Ecto.Migration

  # Tabela de ligação N:N: um livro tem vários gêneros e um gênero tem vários livros.
  # Sem id próprio: a chave é o par (livro_id, genero_id).
  def change do
    create table(:livro_generos, primary_key: false) do
      add :livro_id, references(:livros, on_delete: :delete_all), null: false, primary_key: true
      add :genero_id, references(:generos, on_delete: :delete_all), null: false, primary_key: true
    end

    create index(:livro_generos, [:genero_id])
  end
end
