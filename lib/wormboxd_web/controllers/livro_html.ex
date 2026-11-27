defmodule WormboxdWeb.LivroHTML do
  use WormboxdWeb, :html

  embed_templates "livro_html/*"

  @doc "Distribuição das avaliações (5★ em cima), como o Distribuicao do Livro.jsx."
  attr :votos, :list, required: true, doc: "[qtd 1★, 2★, 3★, 4★, 5★]"
  attr :total, :integer, required: true

  def distribuicao(assigns) do
    ~H"""
    <ul class="livro-dist" aria-label="Distribuição das avaliações">
      <li :for={n <- 5..1//-1} class="livro-dist-linha">
        <span class="livro-dist-rotulo">{n} ★</span>
        <div class="livro-dist-barra">
          <div class="livro-dist-fill" style={"width: #{pct(Enum.at(@votos, n - 1), @total)}%"} />
        </div>
        <span class="livro-dist-qtd">{Enum.at(@votos, n - 1)}</span>
      </li>
    </ul>
    """
  end

  defp pct(_qtd, 0), do: 0
  defp pct(qtd, total), do: Float.round(qtd / total * 100, 1)

  @doc "Uma resenha (o Resenha do Livro.jsx)."
  attr :nome, :string, required: true
  attr :nota, :float, required: true
  attr :texto, :string, default: nil
  attr :data, :any, default: nil
  attr :voce, :boolean, default: false

  def resenha(assigns) do
    ~H"""
    <li class="livro-resenha">
      <div class="livro-resenha-avatar" aria-hidden="true">{String.first(@nome)}</div>
      <div class="livro-resenha-corpo">
        <div class="livro-resenha-topo">
          <p class="livro-resenha-nome">
            {@nome}<span :if={@voce} class="livro-resenha-voce">Você</span>
          </p>
          <div class="livro-resenha-nota">
            <.estrelas value={@nota} size={16} />
            <span>{formatar_nota(@nota)}</span>
          </div>
        </div>
        <p :if={@texto} class="livro-resenha-texto">{@texto}</p>
        <p :if={@data} class="livro-resenha-data">Avaliado em {data_curta(@data)}</p>
      </div>
    </li>
    """
  end

  def total_avaliacoes(1), do: "1 avaliação"
  def total_avaliacoes(n), do: "#{milhar(n)} avaliações"
end
