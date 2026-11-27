defmodule Wormboxd.Avaliacoes do
  @moduledoc """
  The Avaliacoes context.
  """

  import Ecto.Query, warn: false
  alias Wormboxd.Repo

  alias Wormboxd.Avaliacoes.Avaliacao

  @doc """
  Returns the list of avaliacoes.

  ## Examples

      iex> list_avaliacoes()
      [%Avaliacao{}, ...]

  """
  def list_avaliacoes do
    Repo.all(Avaliacao)
  end

  @doc """
  Gets a single avaliacao.

  Raises `Ecto.NoResultsError` if the Avaliacao does not exist.

  ## Examples

      iex> get_avaliacao!(123)
      %Avaliacao{}

      iex> get_avaliacao!(456)
      ** (Ecto.NoResultsError)

  """
  def get_avaliacao!(id), do: Repo.get!(Avaliacao, id)

  @doc """
  Creates a avaliacao.

  ## Examples

      iex> create_avaliacao(%{field: value})
      {:ok, %Avaliacao{}}

      iex> create_avaliacao(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_avaliacao(attrs) do
    %Avaliacao{}
    |> Avaliacao.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a avaliacao.

  ## Examples

      iex> update_avaliacao(avaliacao, %{field: new_value})
      {:ok, %Avaliacao{}}

      iex> update_avaliacao(avaliacao, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_avaliacao(%Avaliacao{} = avaliacao, attrs) do
    avaliacao
    |> Avaliacao.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a avaliacao.

  ## Examples

      iex> delete_avaliacao(avaliacao)
      {:ok, %Avaliacao{}}

      iex> delete_avaliacao(avaliacao)
      {:error, %Ecto.Changeset{}}

  """
  def delete_avaliacao(%Avaliacao{} = avaliacao) do
    Repo.delete(avaliacao)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking avaliacao changes.

  ## Examples

      iex> change_avaliacao(avaliacao)
      %Ecto.Changeset{data: %Avaliacao{}}

  """
  def change_avaliacao(%Avaliacao{} = avaliacao, attrs \\ %{}) do
    Avaliacao.changeset(avaliacao, attrs)
  end

  @doc "A avaliação que um usuário fez de um livro, ou nil."
  def get_avaliacao(usuario_id, livro_id),
    do: Repo.get_by(Avaliacao, usuario_id: usuario_id, livro_id: livro_id)

  @doc """
  Cria a avaliação ou edita a que já existe (o salvarAvaliacao do React).
  usuario_id e livro_id vêm do servidor, nunca do formulário.
  """
  def salvar_avaliacao(usuario_id, livro_id, attrs) do
    (get_avaliacao(usuario_id, livro_id) || %Avaliacao{usuario_id: usuario_id, livro_id: livro_id})
    |> Avaliacao.changeset(attrs)
    |> Repo.insert_or_update()
  end

  @doc "Resenhas de um livro (página do livro), com quem escreveu. As mais recentes primeiro."
  def avaliacoes_do_livro(livro_id) do
    from(a in Avaliacao,
      where: a.livro_id == ^livro_id,
      order_by: [desc: a.updated_at],
      preload: :usuario
    )
    |> Repo.all()
  end

  @doc "\"Minhas avaliações\" do Perfil, com o livro e o autor. As mais recentes primeiro."
  def avaliacoes_do_usuario(usuario_id) do
    from(a in Avaliacao,
      where: a.usuario_id == ^usuario_id,
      order_by: [desc: a.updated_at],
      preload: [livro: :autor]
    )
    |> Repo.all()
  end
end
