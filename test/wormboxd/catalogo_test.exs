defmodule Wormboxd.CatalogoTest do
  use Wormboxd.DataCase

  alias Wormboxd.Catalogo

  describe "autores" do
    alias Wormboxd.Catalogo.Autor

    import Wormboxd.CatalogoFixtures

    @invalid_attrs %{
      local: nil,
      slug: nil,
      nome: nil,
      foto: nil,
      ocupacao: nil,
      nascimento: nil,
      falecimento: nil,
      bio: nil
    }

    test "list_autores/0 returns all autores" do
      autor = autor_fixture()
      assert Catalogo.list_autores() == [autor]
    end

    test "get_autor!/1 returns the autor with given id" do
      autor = autor_fixture()
      assert Catalogo.get_autor!(autor.id) == autor
    end

    test "create_autor/1 with valid data creates a autor" do
      valid_attrs = %{
        local: "some local",
        slug: "some-slug",
        nome: "some nome",
        foto: "some foto",
        ocupacao: "some ocupacao",
        nascimento: ~D[2026-11-26],
        falecimento: ~D[2026-11-26],
        bio: "some bio"
      }

      assert {:ok, %Autor{} = autor} = Catalogo.create_autor(valid_attrs)
      assert autor.local == "some local"
      assert autor.slug == "some-slug"
      assert autor.nome == "some nome"
      assert autor.foto == "some foto"
      assert autor.ocupacao == "some ocupacao"
      assert autor.nascimento == ~D[2026-11-26]
      assert autor.falecimento == ~D[2026-11-26]
      assert autor.bio == "some bio"
    end

    test "create_autor/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Catalogo.create_autor(@invalid_attrs)
    end

    test "update_autor/2 with valid data updates the autor" do
      autor = autor_fixture()

      update_attrs = %{
        local: "some updated local",
        slug: "some-updated-slug",
        nome: "some updated nome",
        foto: "some updated foto",
        ocupacao: "some updated ocupacao",
        nascimento: ~D[2026-11-27],
        falecimento: ~D[2026-11-27],
        bio: "some updated bio"
      }

      assert {:ok, %Autor{} = autor} = Catalogo.update_autor(autor, update_attrs)
      assert autor.local == "some updated local"
      assert autor.slug == "some-updated-slug"
      assert autor.nome == "some updated nome"
      assert autor.foto == "some updated foto"
      assert autor.ocupacao == "some updated ocupacao"
      assert autor.nascimento == ~D[2026-11-27]
      assert autor.falecimento == ~D[2026-11-27]
      assert autor.bio == "some updated bio"
    end

    test "update_autor/2 with invalid data returns error changeset" do
      autor = autor_fixture()
      assert {:error, %Ecto.Changeset{}} = Catalogo.update_autor(autor, @invalid_attrs)
      assert autor == Catalogo.get_autor!(autor.id)
    end

    test "delete_autor/1 deletes the autor" do
      autor = autor_fixture()
      assert {:ok, %Autor{}} = Catalogo.delete_autor(autor)
      assert_raise Ecto.NoResultsError, fn -> Catalogo.get_autor!(autor.id) end
    end

    test "change_autor/1 returns a autor changeset" do
      autor = autor_fixture()
      assert %Ecto.Changeset{} = Catalogo.change_autor(autor)
    end
  end

  describe "livros" do
    alias Wormboxd.Catalogo.Livro

    import Wormboxd.CatalogoFixtures

    @invalid_attrs %{titulo: nil, sinopse: nil, capa: nil, ano: nil, paginas: nil}

    # list_livros/0 faz preload de :autor e get_livro!/1 de :autor e :generos,
    # então comparamos por id em vez de comparar os structs.
    test "list_livros/0 returns all livros" do
      livro = livro_fixture()
      assert Enum.map(Catalogo.list_livros(), & &1.id) == [livro.id]
    end

    test "get_livro!/1 returns the livro with given id" do
      livro = livro_fixture()
      encontrado = Catalogo.get_livro!(livro.id)

      assert encontrado.id == livro.id
      assert encontrado.titulo == livro.titulo
      assert encontrado.autor.id == livro.autor_id
    end

    test "create_livro/1 with valid data creates a livro" do
      autor = autor_fixture()

      valid_attrs = %{
        titulo: "some titulo",
        sinopse: "some sinopse",
        capa: "some capa",
        ano: 42,
        paginas: 42,
        autor_id: autor.id
      }

      assert {:ok, %Livro{} = livro} = Catalogo.create_livro(valid_attrs)
      assert livro.titulo == "some titulo"
      assert livro.sinopse == "some sinopse"
      assert livro.capa == "some capa"
      assert livro.ano == 42
      assert livro.paginas == 42
    end

    test "create_livro/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Catalogo.create_livro(@invalid_attrs)
    end

    test "update_livro/2 with valid data updates the livro" do
      livro = livro_fixture()

      update_attrs = %{
        titulo: "some updated titulo",
        sinopse: "some updated sinopse",
        capa: "some updated capa",
        ano: 43,
        paginas: 43
      }

      assert {:ok, %Livro{} = livro} = Catalogo.update_livro(livro, update_attrs)
      assert livro.titulo == "some updated titulo"
      assert livro.sinopse == "some updated sinopse"
      assert livro.capa == "some updated capa"
      assert livro.ano == 43
      assert livro.paginas == 43
    end

    test "update_livro/2 with invalid data returns error changeset" do
      livro = livro_fixture()
      assert {:error, %Ecto.Changeset{}} = Catalogo.update_livro(livro, @invalid_attrs)
      assert Catalogo.get_livro!(livro.id).titulo == livro.titulo
    end

    test "delete_livro/1 deletes the livro" do
      livro = livro_fixture()
      assert {:ok, %Livro{}} = Catalogo.delete_livro(livro)
      assert_raise Ecto.NoResultsError, fn -> Catalogo.get_livro!(livro.id) end
    end

    test "change_livro/1 returns a livro changeset" do
      livro = livro_fixture()
      assert %Ecto.Changeset{} = Catalogo.change_livro(livro)
    end
  end
end
