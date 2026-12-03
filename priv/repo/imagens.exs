# Capas e fotos de autor do catálogo (ver Wormboxd.Catalogo.Imagens).
#
#     mix run priv/repo/imagens.exs
#
# 1. Baixa da Open Library (https://openlibrary.org) a capa de cada livro que
#    ainda não tem arquivo em priv/static/images/capas/.
# 2. Atualiza livros.capa e autores.foto no banco com os arquivos que existem
#    nas pastas, sem apagar mais nada (ao contrário do seeds.exs).
#
# Nunca sobrescreve um arquivo que já existe. Para trocar uma capa (ex.: pôr a
# da edição brasileira), substitua o arquivo à mão e rode de novo. As fotos dos
# autores não são baixadas: coloque em priv/static/images/autores/<slug>.jpg.

alias Wormboxd.Catalogo
alias Wormboxd.Catalogo.Imagens

# Busca na Open Library o id da primeira capa encontrada para o livro (ou nil)
buscar_capa = fn livro ->
  buscas = [
    [title: livro.titulo, author: livro.autor.nome],
    [q: "#{livro.titulo} #{livro.autor.nome}"]
  ]

  Enum.find_value(buscas, fn params ->
    case Req.get("https://openlibrary.org/search.json",
           params: params ++ [fields: "title,cover_i", limit: 5]
         ) do
      {:ok, %{status: 200, body: %{"docs" => docs}}} -> Enum.find_value(docs, & &1["cover_i"])
      _ -> nil
    end
  end)
end

baixar = fn url, destino ->
  case Req.get(url, decode_body: false) do
    {:ok, %{status: 200, body: imagem}} -> File.write!(destino, imagem)
    {:ok, %{status: status}} -> {:error, "a Open Library respondeu #{status}"}
    {:error, erro} -> {:error, Exception.message(erro)}
  end
end

# ---------- Capas ----------
IO.puts("Capas (#{Imagens.pasta("capas")}):")
File.mkdir_p!(Imagens.pasta("capas"))

for livro <- Catalogo.list_livros() do
  if Imagens.capa(livro.titulo) do
    IO.puts("  = #{livro.titulo}: já tem arquivo")
  else
    destino = Path.join(Imagens.pasta("capas"), Imagens.nome_capa(livro.titulo) <> ".jpg")

    with id when is_integer(id) <- buscar_capa.(livro),
         :ok <- baixar.("https://covers.openlibrary.org/b/id/#{id}-L.jpg", destino) do
      IO.puts("  + #{livro.titulo}: baixada -> #{destino}")
    else
      nil ->
        IO.puts("  ! #{livro.titulo}: nenhuma capa encontrada; coloque o arquivo em #{destino}")

      {:error, motivo} ->
        IO.puts("  ! #{livro.titulo}: erro ao baixar (#{motivo})")
    end
  end

  {:ok, _} = Catalogo.update_livro(livro, %{capa: Imagens.capa(livro.titulo)})
end

# ---------- Fotos dos autores ----------
IO.puts("\nFotos dos autores (#{Imagens.pasta("autores")}):")

for autor <- Catalogo.list_autores() do
  foto = Imagens.foto(autor.slug)
  {:ok, _} = Catalogo.update_autor(autor, %{foto: foto})

  if foto,
    do: IO.puts("  = #{autor.nome}: #{foto}"),
    else: IO.puts("  ! #{autor.nome}: sem foto (#{Imagens.pasta("autores")}/#{autor.slug}.jpg)")
end
