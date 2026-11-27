defmodule Wormboxd.AvaliacoesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Wormboxd.Avaliacoes` context.
  """

  @doc """
  Generate a avaliacao.
  """
  def avaliacao_fixture(attrs \\ %{}) do
    {:ok, avaliacao} =
      attrs
      |> Enum.into(%{
        nota: 120.5,
        resenha: "some resenha"
      })
      |> Wormboxd.Avaliacoes.create_avaliacao()

    avaliacao
  end
end
