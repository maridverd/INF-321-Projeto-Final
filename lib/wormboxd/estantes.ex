defmodule Wormboxd.Estantes do
  @moduledoc """
  The Estantes context.
  """

  import Ecto.Query, warn: false
  alias Wormboxd.Repo

  alias Wormboxd.Estantes.ItemEstante
  alias Wormboxd.Notificacoes

  @doc """
  Returns the list of estante.

  ## Examples

      iex> list_estante()
      [%ItemEstante{}, ...]

  """
  def list_estante do
    Repo.all(ItemEstante)
  end

  @doc """
  Gets a single item_estante.

  Raises `Ecto.NoResultsError` if the Item estante does not exist.

  ## Examples

      iex> get_item_estante!(123)
      %ItemEstante{}

      iex> get_item_estante!(456)
      ** (Ecto.NoResultsError)

  """
  def get_item_estante!(id), do: Repo.get!(ItemEstante, id)

  @doc """
  Creates a item_estante.

  ## Examples

      iex> create_item_estante(%{field: value})
      {:ok, %ItemEstante{}}

      iex> create_item_estante(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_item_estante(attrs) do
    %ItemEstante{}
    |> ItemEstante.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a item_estante.

  ## Examples

      iex> update_item_estante(item_estante, %{field: new_value})
      {:ok, %ItemEstante{}}

      iex> update_item_estante(item_estante, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_item_estante(%ItemEstante{} = item_estante, attrs) do
    item_estante
    |> ItemEstante.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a item_estante.

  ## Examples

      iex> delete_item_estante(item_estante)
      {:ok, %ItemEstante{}}

      iex> delete_item_estante(item_estante)
      {:error, %Ecto.Changeset{}}

  """
  def delete_item_estante(%ItemEstante{} = item_estante) do
    Repo.delete(item_estante)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking item_estante changes.

  ## Examples

      iex> change_item_estante(item_estante)
      %Ecto.Changeset{data: %ItemEstante{}}

  """
  def change_item_estante(%ItemEstante{} = item_estante, attrs \\ %{}) do
    ItemEstante.changeset(item_estante, attrs)
  end

  @doc """
  Itens da estante do usuário com um status (:lendo, :lido, :quero_ler),
  com o livro e o autor carregados. Os mais recentes primeiro.
  `limite` corta a lista (nil = todos).
  """
  def itens_por_status(usuario_id, status, limite \\ nil) do
    from(e in ItemEstante,
      where: e.usuario_id == ^usuario_id and e.status == ^status,
      order_by: [desc: e.updated_at, desc: e.id],
      preload: [livro: :autor]
    )
    |> limitar(limite)
    |> Repo.all()
  end

  @doc "Só os livros de um status (ex. a prateleira \"Lendo Agora\" da Home)."
  def livros_por_status(usuario_id, status, limite \\ nil) do
    usuario_id |> itens_por_status(status, limite) |> Enum.map(& &1.livro)
  end

  # nil = sem limite
  defp limitar(query, nil), do: query
  defp limitar(query, limite), do: limit(query, ^limite)

  @doc "O item da estante de um usuário para um livro, ou nil."
  def get_item(usuario_id, livro_id),
    do: Repo.get_by(ItemEstante, usuario_id: usuario_id, livro_id: livro_id)

  @doc """
  Coloca o livro na estante ou muda o status/progresso, se já estiver lá.
  Quando o livro passa a "lido" (e antes não era), avisa os amigos do usuário.
  """
  def definir_status(usuario_id, livro_id, attrs) do
    existente = get_item(usuario_id, livro_id)
    # status antes da mudança; nil se o livro ainda não estava na estante
    status_antes = existente && existente.status

    (existente || %ItemEstante{usuario_id: usuario_id, livro_id: livro_id})
    |> ItemEstante.changeset(attrs)
    |> Repo.insert_or_update()
    |> case do
      {:ok, item} ->
        if item.status == :lido and status_antes != :lido do
          Notificacoes.notificar_amigos(usuario_id, :amigo_terminou_livro, livro_id)
        end

        {:ok, item}

      error ->
        error
    end
  end

  @doc "Tira o livro da estante."
  def remover(usuario_id, livro_id) do
    from(e in ItemEstante, where: e.usuario_id == ^usuario_id and e.livro_id == ^livro_id)
    |> Repo.delete_all()
  end
end
