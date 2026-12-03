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

    test "create_avaliacao/1 with valid data creates a avaliacao" do
      valid_attrs = %{nota: 120.5, resenha: "some resenha"}

      assert {:ok, %Avaliacao{} = avaliacao} = Avaliacoes.create_avaliacao(valid_attrs)
      assert avaliacao.nota == 120.5
      assert avaliacao.resenha == "some resenha"
    end

    test "create_avaliacao/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Avaliacoes.create_avaliacao(@invalid_attrs)
    end

    test "update_avaliacao/2 with valid data updates the avaliacao" do
      avaliacao = avaliacao_fixture()
      update_attrs = %{nota: 456.7, resenha: "some updated resenha"}

      assert {:ok, %Avaliacao{} = avaliacao} =
               Avaliacoes.update_avaliacao(avaliacao, update_attrs)

      assert avaliacao.nota == 456.7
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
