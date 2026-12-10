defmodule Wormboxd.AvaliacoesTest do
  use Wormboxd.DataCase

  alias Wormboxd.Avaliacoes

  describe "avaliacoes" do
    alias Wormboxd.Avaliacoes.Avaliacao

    import Wormboxd.AvaliacoesFixtures

    @invalid_attrs %{nota: nil, resenha: nil}

    test "list_avaliacoes/0 returns all avaliacoes" do
      avaliacao = avaliacao_fixture()
      assert Avaliacoes.list_avaliacoes() == [avaliacao]
    end

    test "get_avaliacao!/1 returns the avaliacao with given id" do
      avaliacao = avaliacao_fixture()
      assert Avaliacoes.get_avaliacao!(avaliacao.id) == avaliacao
    end

    # O app não usa create_avaliacao/1: quem salva é salvar_avaliacao/3, que
    # recebe o usuário e o livro (as colunas não passam pelo changeset).
    test "salvar_avaliacao/3 salva nota e resenha" do
      usuario = Wormboxd.ContasFixtures.usuario_fixture()
      livro = Wormboxd.CatalogoFixtures.livro_fixture()

      assert {:ok, %Avaliacao{} = avaliacao} =
               Avaliacoes.salvar_avaliacao(usuario.id, livro.id, %{
                 nota: 4.5,
                 resenha: "some resenha"
               })

      assert avaliacao.nota == 4.5
      assert avaliacao.resenha == "some resenha"
      assert avaliacao.usuario_id == usuario.id
      assert avaliacao.livro_id == livro.id
    end

    test "salvar_avaliacao/3 recusa nota fora da escala de 0,5 a 5" do
      usuario = Wormboxd.ContasFixtures.usuario_fixture()
      livro = Wormboxd.CatalogoFixtures.livro_fixture()

      assert {:error, changeset} =
               Avaliacoes.salvar_avaliacao(usuario.id, livro.id, %{nota: 120.5})

      assert "A nota vai de 0,5 a 5, de meia em meia." in errors_on(changeset).nota
    end

    test "create_avaliacao/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Avaliacoes.create_avaliacao(@invalid_attrs)
    end

    test "update_avaliacao/2 with valid data updates the avaliacao" do
      avaliacao = avaliacao_fixture()
      update_attrs = %{nota: 3.0, resenha: "some updated resenha"}

      assert {:ok, %Avaliacao{} = avaliacao} =
               Avaliacoes.update_avaliacao(avaliacao, update_attrs)

      assert avaliacao.nota == 3.0
      assert avaliacao.resenha == "some updated resenha"
    end

    test "update_avaliacao/2 with invalid data returns error changeset" do
      avaliacao = avaliacao_fixture()
      assert {:error, %Ecto.Changeset{}} = Avaliacoes.update_avaliacao(avaliacao, @invalid_attrs)
      assert avaliacao == Avaliacoes.get_avaliacao!(avaliacao.id)
    end

    test "delete_avaliacao/1 deletes the avaliacao" do
      avaliacao = avaliacao_fixture()
      assert {:ok, %Avaliacao{}} = Avaliacoes.delete_avaliacao(avaliacao)
      assert_raise Ecto.NoResultsError, fn -> Avaliacoes.get_avaliacao!(avaliacao.id) end
    end

    test "change_avaliacao/1 returns a avaliacao changeset" do
      avaliacao = avaliacao_fixture()
      assert %Ecto.Changeset{} = Avaliacoes.change_avaliacao(avaliacao)
    end
  end
end
