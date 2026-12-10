defmodule Wormboxd.CatalogoFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Wormboxd.Catalogo` context.
  """

  @doc """
  Generate a unique autor nome.
  """
  def unique_autor_nome, do: "some nome#{System.unique_integer([:positive])}"

  @doc """
  Generate a unique autor slug.
  """
  def unique_autor_slug, do: "some-slug-#{System.unique_integer([:positive])}"

  @doc """
  Generate a autor.
  """
  def autor_fixture(attrs \\ %{}) do
    {:ok, autor} =
      attrs
      |> Enum.into(%{
        bio: "some bio",
        falecimento: ~D[2026-11-26],
        foto: "some foto",
        local: "some local",
        nascimento: ~D[2026-11-26],
        nome: unique_autor_nome(),
        ocupacao: "some ocupacao",
        slug: unique_autor_slug()
      })
      |> Wormboxd.Catalogo.create_autor()

    autor
  end

  @doc """
  Generate a livro.
  """
  def livro_fixture(attrs \\ %{}) do
    {:ok, livro} =
      attrs
      |> Enum.into(%{
        ano: 42,
        capa: "some capa",
        paginas: 42,
        sinopse: "some sinopse",
        titulo: "some titulo"
      })
      # livro exige autor (validate_required([:autor_id]) no changeset)
      |> Map.put_new_lazy(:autor_id, fn -> autor_fixture().id end)
      |> Wormboxd.Catalogo.create_livro()

    livro
  end
end
