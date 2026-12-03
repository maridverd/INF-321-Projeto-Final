defmodule Wormboxd.Repo.Migrations.CreateEstante do
  use Ecto.Migration

  def change do
    create table(:estante) do
      # lendo | lido | quero_ler (Ecto.Enum no schema)
      add :status, :string, null: false
      # 0 a 100, opcional (barra do "Lendo agora" no Perfil)
      add :progresso, :integer
      add :usuario_id, references(:usuarios, on_delete: :delete_all), null: false
      add :livro_id, references(:livros, on_delete: :delete_all), null: false

      timestamps(type: :utc_datetime)
    end

    # um livro aparece uma vez só na estante de cada usuário
    create unique_index(:estante, [:usuario_id, :livro_id])
    create index(:estante, [:livro_id])

    create constraint(:estante, :status_valido, check: "status IN ('lendo', 'lido', 'quero_ler')")

    create constraint(:estante, :progresso_valido,
             check: "progresso IS NULL OR (progresso >= 0 AND progresso <= 100)"
           )
  end
end
