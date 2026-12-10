defmodule Wormboxd.EstantesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Wormboxd.Estantes` context.
  """

  @doc """
  Gera um item de estante.

  `usuario_id` e `livro_id` não passam pelo changeset (o contexto define antes),
  então o item é criado pela função que o app usa de verdade:
  `Estantes.definir_status/3`.
  """
  def item_estante_fixture(attrs \\ %{}) do
    attrs = Enum.into(attrs, %{progresso: 42, status: :lendo})

    {usuario_id, attrs} =
      Map.pop_lazy(attrs, :usuario_id, fn -> Wormboxd.ContasFixtures.usuario_fixture().id end)

    {livro_id, attrs} =
      Map.pop_lazy(attrs, :livro_id, fn -> Wormboxd.CatalogoFixtures.livro_fixture().id end)

    {:ok, item_estante} = Wormboxd.Estantes.definir_status(usuario_id, livro_id, attrs)

    item_estante
  end
end
