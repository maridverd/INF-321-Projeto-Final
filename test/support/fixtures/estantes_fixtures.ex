defmodule Wormboxd.EstantesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Wormboxd.Estantes` context.
  """

  @doc """
  Generate a item_estante.
  """
  def item_estante_fixture(attrs \\ %{}) do
    {:ok, item_estante} =
      attrs
      |> Enum.into(%{
        progresso: 42,
        status: :lendo
      })
      |> Wormboxd.Estantes.create_item_estante()

    item_estante
  end
end
