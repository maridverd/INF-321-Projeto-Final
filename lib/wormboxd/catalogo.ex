defmodule Wormboxd.Catalogo do
  @moduledoc """
  The Catalogo context.
  """

  import Ecto.Query, warn: false
  alias Wormboxd.Repo

  alias Wormboxd.Catalogo.Autor

  @doc """
  Returns the list of autores.

  ## Examples

      iex> list_autores()
      [%Autor{}, ...]

  """
  def list_autores do
    Autor |> order_by(:nome) |> Repo.all()
  end

  @doc """
  Gets a single autor.

  Raises `Ecto.NoResultsError` if the Autor does not exist.

  ## Examples

      iex> get_autor!(123)
      %Autor{}

      iex> get_autor!(456)
      ** (Ecto.NoResultsError)

  """
  def get_autor!(id), do: Repo.get!(Autor, id)

  @doc """
  Creates a autor.

  ## Examples

      iex> create_autor(%{field: value})
      {:ok, %Autor{}}

      iex> create_autor(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_autor(attrs) do
    %Autor{}
    |> Autor.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a autor.

  ## Examples

      iex> update_autor(autor, %{field: new_value})
      {:ok, %Autor{}}

      iex> update_autor(autor, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_autor(%Autor{} = autor, attrs) do
    autor
    |> Autor.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a autor.

  ## Examples

      iex> delete_autor(autor)
      {:ok, %Autor{}}

      iex> delete_autor(autor)
      {:error, %Ecto.Changeset{}}

  """
  def delete_autor(%Autor{} = autor) do
    Repo.delete(autor)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking autor changes.

  ## Examples

      iex> change_autor(autor)
      %Ecto.Changeset{data: %Autor{}}

  """
  def change_autor(%Autor{} = autor, attrs \\ %{}) do
    Autor.changeset(autor, attrs)
  end

  alias Wormboxd.Catalogo.Livro

  @doc """
  Returns the list of livros.

  ## Examples

      iex> list_livros()
      [%Livro{}, ...]

  """
  def list_livros do
    Livro |> order_by(:titulo) |> preload(:autor) |> Repo.all()
  end

  @doc """
  Gets a single livro.

  Raises `Ecto.NoResultsError` if the Livro does not exist.

  ## Examples

      iex> get_livro!(123)
      %Livro{}

      iex> get_livro!(456)
      ** (Ecto.NoResultsError)

  """
  def get_livro!(id), do: Livro |> Repo.get!(id) |> Repo.preload([:autor, :generos])

  @doc """
  Creates a livro.

  ## Examples

      iex> create_livro(%{field: value})
      {:ok, %Livro{}}

      iex> create_livro(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_livro(attrs) do
    %Livro{}
    |> Livro.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a livro.

  ## Examples

      iex> update_livro(livro, %{field: new_value})
      {:ok, %Livro{}}

      iex> update_livro(livro, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_livro(%Livro{} = livro, attrs) do
    livro
    |> Livro.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a livro.

  ## Examples

      iex> delete_livro(livro)
      {:ok, %Livro{}}

      iex> delete_livro(livro)
      {:error, %Ecto.Changeset{}}

  """
  def delete_livro(%Livro{} = livro) do
    Repo.delete(livro)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking livro changes.

  ## Examples

      iex> change_livro(livro)
      %Ecto.Changeset{data: %Livro{}}

  """
  def change_livro(%Livro{} = livro, attrs \\ %{}) do
    Livro.changeset(livro, attrs)
  end

  alias Wormboxd.Catalogo.Genero
  alias Wormboxd.Avaliacoes.Avaliacao
  alias Wormboxd.Estantes.ItemEstante

  @doc "Página do autor: o autor com as outras obras, pelo slug da URL."
  def get_autor_por_slug!(slug) do
    Autor |> Repo.get_by!(slug: slug) |> Repo.preload(:obras)
  end

  @doc "Livros do catálogo de um autor (\"Livros de...\" e \"Mais de...\"), sem o livro `exceto_id`."
  def livros_do_autor(autor_id, exceto_id \\ nil) do
    from(l in Livro,
      where: l.autor_id == ^autor_id,
      order_by: [asc: l.ano, asc: l.titulo],
      preload: :autor
    )
    |> then(fn q -> if exceto_id, do: where(q, [l], l.id != ^exceto_id), else: q end)
    |> Repo.all()
  end

  @doc "Os gêneros da Pesquisa, na ordem em que foram cadastrados."
  def list_generos, do: Genero |> order_by(:id) |> Repo.all()

  @doc """
  Sugestões da barra de pesquisa (enquanto a pessoa digita): até `limite` livros
  cujo título ou autor contém `termo`. Os mais próximos vêm primeiro: título que
  começa com o termo, depois título que contém, depois só o autor.
  Termo vazio = lista vazia.
  """
  def sugerir_livros(termo, limite \\ 6) do
    termo = String.trim(termo || "")

    if termo == "" do
      []
    else
      # % e _ digitados pela pessoa viram texto normal, não curingas do LIKE
      escapado = String.replace(termo, ~r/[%_\\]/, "\\\\\\0")
      contem = "%" <> escapado <> "%"
      comeca = escapado <> "%"

      from(l in Livro,
        join: a in assoc(l, :autor),
        where: ilike(l.titulo, ^contem) or ilike(a.nome, ^contem),
        order_by: [
          desc: fragment("? ILIKE ?", l.titulo, ^comeca),
          desc: fragment("? ILIKE ?", l.titulo, ^contem),
          asc: l.titulo
        ],
        limit: ^limite
      )
      |> Repo.all()
    end
  end

  @doc """
  Pesquisa: título ou nome do autor contendo `termo` (sem diferenciar maiúsculas),
  opcionalmente só de um gênero. Termo vazio + gênero = todos os livros do gênero.
  """
  def buscar_livros(termo, genero \\ nil) do
    termo = String.trim(termo || "")

    from(l in Livro, join: a in assoc(l, :autor), order_by: l.titulo, preload: [autor: a])
    |> then(fn q ->
      if termo == "" do
        q
      else
        padrao = "%" <> String.replace(termo, ~r/[%_\\]/, "\\\\\\0") <> "%"
        where(q, [l, a], ilike(l.titulo, ^padrao) or ilike(a.nome, ^padrao))
      end
    end)
    |> then(fn q ->
      if genero in [nil, ""] do
        q
      else
        where(
          q,
          [l],
          l.id in subquery(
            from lg in "livro_generos",
              join: g in Genero,
              on: g.id == lg.genero_id,
              where: g.nome == ^genero,
              select: lg.livro_id
          )
        )
      end
    end)
    |> Repo.all()
  end

  @doc """
  Prateleira "Recomendados": os livros com a maior média de notas que o
  usuário ainda não tem na estante. Livros sem avaliação vão para o fim.
  Com `limite: nil` traz todos (página "Ver todos").
  """
  def recomendados(usuario_id, limite \\ 10) do
    na_estante = from e in ItemEstante, where: e.usuario_id == ^usuario_id, select: e.livro_id

    from(l in Livro,
      left_join: a in assoc(l, :avaliacoes),
      where: l.id not in subquery(na_estante),
      group_by: l.id,
      order_by: [desc_nulls_last: avg(a.nota), asc: l.titulo],
      preload: :autor
    )
    |> limitar(limite)
    |> Repo.all()
  end

  # nil = sem limite
  defp limitar(query, nil), do: query
  defp limitar(query, limite), do: limit(query, ^limite)

  @doc """
  Resumo das notas de um livro (página do livro): média, total e a
  distribuição por estrela, como o resumoNotas() do React.
  `votos` é [qtd de 1★, 2★, 3★, 4★, 5★]; meia estrela conta na estrela inteira mais próxima.
  """
  def resumo_notas(livro_id) do
    notas = Repo.all(from a in Avaliacao, where: a.livro_id == ^livro_id, select: a.nota)
    total = length(notas)

    votos =
      Enum.reduce(notas, [0, 0, 0, 0, 0], fn nota, acc ->
        estrela = nota |> round() |> max(1) |> min(5)
        List.update_at(acc, estrela - 1, &(&1 + 1))
      end)

    media = if total > 0, do: Float.round(Enum.sum(notas) / total, 1), else: nil
    %{media: media, total: total, votos: votos}
  end

  @doc "Estatísticas da página do autor: total de avaliações e nota média dos livros dele."
  def resumo_autor(autor_id) do
    from(a in Avaliacao,
      join: l in assoc(a, :livro),
      where: l.autor_id == ^autor_id,
      select: %{total: count(a.id), media: avg(a.nota)}
    )
    |> Repo.one()
  end
end
