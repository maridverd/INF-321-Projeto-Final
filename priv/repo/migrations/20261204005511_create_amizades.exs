defmodule Wormboxd.Repo.Migrations.CreateAmizades do
  use Ecto.Migration

  def change do
    create table(:amizades) do
      add :solicitante_id, references(:usuarios, on_delete: :delete_all), null: false
      add :destinatario_id, references(:usuarios, on_delete: :delete_all), null: false
      add :status, :string, null: false, default: "pendente"
      timestamps(type: :utc_datetime)
    end

    create unique_index(:amizades, [:solicitante_id, :destinatario_id])
    create index(:amizades, [:destinatario_id])

    create constraint(:amizades, :status_valido, check: "status IN ('pendente', 'aceita')")

    create constraint(:amizades, :nao_amigo_de_si_mesmo,
             check: "solicitante_id <> destinatario_id"
           )
  end
end
