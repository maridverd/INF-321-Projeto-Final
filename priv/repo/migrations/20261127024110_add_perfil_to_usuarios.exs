defmodule Wormboxd.Repo.Migrations.AddPerfilToUsuarios do
  use Ecto.Migration

  # Campos do Cadastro e da tela Configurações
  def change do
    alter table(:usuarios) do
      add :nome, :string, null: false
      add :username, :string, null: false
      # guardado só com os dígitos (ex. 31999999999); a máscara é só na tela
      add :telefone, :string
      add :bio, :text
      # caminho do arquivo (ex. /uploads/12.jpg), não a imagem
      add :foto, :string
    end

    create unique_index(:usuarios, [:username])
  end
end
