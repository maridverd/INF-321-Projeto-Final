defmodule Wormboxd.AvaliacoesFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Wormboxd.Avaliacoes` context.
  """

  @doc """
  Gera uma avaliação.

  A nota vai de 0,5 a 5, de meia em meia (`validate_inclusion` no changeset), e
  `usuario_id` / `livro_id` não passam pelo changeset — o contexto define antes.
  Por isso usamos `Avaliacoes.salvar_avaliacao/3`, a função que o app usa.
  """
  def avaliacao_fixture(attrs \\ %{}) do
    attrs = Enum.into(attrs, %{nota: 4.5, resenha: "some resenha"})

    {usuario_id, attrs} =
      Map.pop_lazy(attrs, :usuario_id, fn -> Wormboxd.ContasFixtures.usuario_fixture().id end)

    {livro_id, attrs} =
      Map.pop_lazy(attrs, :livro_id, fn -> Wormboxd.CatalogoFixtures.livro_fixture().id end)

    {:ok, avaliacao} = Wormboxd.Avaliacoes.salvar_avaliacao(usuario_id, livro_id, attrs)

    avaliacao
  end
end
