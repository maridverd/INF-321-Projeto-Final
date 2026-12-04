defmodule Wormboxd.Repo.Migrations.CreateNotificacoes do
  use Ecto.Migration

  def change do
    create table(:notificacoes) do
      # quem recebe a notificação
      add :usuario_id, references(:usuarios, on_delete: :delete_all), null: false
      # quem causou (quem mandou o pedido, quem terminou o livro...)
      add :ator_id, references(:usuarios, on_delete: :delete_all), null: false
      # o livro envolvido, quando o tipo tem livro (ex.: amigo terminou um livro)
      add :livro_id, references(:livros, on_delete: :delete_all)
      # o que aconteceu; os valores válidos ficam no Ecto.Enum do schema
      add :tipo, :string, null: false
      add :status, :string, null: false, default: "nao_lido"

      timestamps(type: :utc_datetime)
    end

    # acelera "minhas notificações" e "quantas não lidas eu tenho" (o contador do sino)
    create index(:notificacoes, [:usuario_id, :status])

    create constraint(:notificacoes, :status_valido, check: "status IN ('lido', 'nao_lido')")
  end
end
