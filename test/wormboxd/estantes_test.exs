defmodule Wormboxd.EstantesTest do
  use Wormboxd.DataCase

  alias Wormboxd.Estantes

  describe "estante" do
    alias Wormboxd.Estantes.ItemEstante

    import Wormboxd.EstantesFixtures

    @invalid_attrs %{status: nil, progresso: nil}

    test "list_estante/0 returns all estante" do
      item_estante = item_estante_fixture()
      assert Estantes.list_estante() == [item_estante]
    end

    test "get_item_estante!/1 returns the item_estante with given id" do
      item_estante = item_estante_fixture()
      assert Estantes.get_item_estante!(item_estante.id) == item_estante
    end

    # O app não usa create_item_estante/1: quem põe um livro na estante é
    # definir_status/3, que recebe o usuário e o livro (as colunas são NOT NULL
    # e não passam pelo changeset).
    test "definir_status/3 põe o livro na estante" do
      usuario = Wormboxd.ContasFixtures.usuario_fixture()
      livro = Wormboxd.CatalogoFixtures.livro_fixture()

      assert {:ok, %ItemEstante{} = item_estante} =
               Estantes.definir_status(usuario.id, livro.id, %{status: :lendo, progresso: 42})

      assert item_estante.status == :lendo
      assert item_estante.progresso == 42
      assert item_estante.usuario_id == usuario.id
      assert item_estante.livro_id == livro.id
    end

    test "create_item_estante/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Estantes.create_item_estante(@invalid_attrs)
    end

    test "update_item_estante/2 with valid data updates the item_estante" do
      item_estante = item_estante_fixture()
      update_attrs = %{status: :lido, progresso: 43}

      assert {:ok, %ItemEstante{} = item_estante} =
               Estantes.update_item_estante(item_estante, update_attrs)

      assert item_estante.status == :lido
      assert item_estante.progresso == 43
    end

    test "update_item_estante/2 with invalid data returns error changeset" do
      item_estante = item_estante_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Estantes.update_item_estante(item_estante, @invalid_attrs)

      assert item_estante == Estantes.get_item_estante!(item_estante.id)
    end

    test "delete_item_estante/1 deletes the item_estante" do
      item_estante = item_estante_fixture()
      assert {:ok, %ItemEstante{}} = Estantes.delete_item_estante(item_estante)
      assert_raise Ecto.NoResultsError, fn -> Estantes.get_item_estante!(item_estante.id) end
    end

    test "change_item_estante/1 returns a item_estante changeset" do
      item_estante = item_estante_fixture()
      assert %Ecto.Changeset{} = Estantes.change_item_estante(item_estante)
    end
  end
end
