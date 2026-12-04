defmodule WormboxdWeb.Componentes do
  @moduledoc """
  Ícones e peças visuais compartilhadas do wormboxd.
  Os SVGs são os mesmos dos componentes React, só com os atributos
  em kebab-case (strokeWidth -> stroke-width).
  """
  use Phoenix.Component

  def icone_inicio(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="26"
      height="26"
      fill="none"
      stroke="currentColor"
      stroke-width="1.6"
      stroke-linejoin="round"
    >
      <path d="M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z" />
    </svg>
    """
  end

  def icone_perfil(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="26"
      height="26"
      fill="none"
      stroke="currentColor"
      stroke-width="1.6"
      stroke-linecap="round"
    >
      <circle cx="12" cy="8" r="4" />
      <path d="M4 21c.9-4 4-6.5 8-6.5s7.1 2.5 8 6.5" />
    </svg>
    """
  end

  def icone_amigos(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="26"
      height="26"
      fill="none"
      stroke="currentColor"
      stroke-width="1.6"
      stroke-linecap="round"
    >
      <circle cx="10" cy="8" r="4" />
      <path d="M2.5 20c.8-3.5 3.8-6 7.5-6s6.7 2.5 7.5 6" />
      <path d="M15.5 4.3a4 4 0 0 1 0 7.4M18.5 14.5c1.6.9 2.7 3 3 5.5" />
    </svg>
    """
  end

  def icone_configuracoes(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="26"
      height="26"
      fill="none"
      stroke="currentColor"
      stroke-width="1.6"
      stroke-linecap="round"
      stroke-linejoin="round"
    >
      <path d="M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z" />
      <circle cx="12" cy="12" r="3" />
    </svg>
    """
  end

  def icone_busca(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="22"
      height="22"
      fill="none"
      stroke="currentColor"
      stroke-width="2.2"
      stroke-linecap="round"
    >
      <circle cx="10.5" cy="10.5" r="7" />
      <path d="m16 16 5 5" />
    </svg>
    """
  end

  def icone_sino(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="28"
      height="28"
      fill="none"
      stroke="currentColor"
      stroke-width="1.7"
      stroke-linejoin="round"
    >
      <path d="M6 17V11a6 6 0 0 1 12 0v6l1.5 1.5h-15z" />
      <path d="M10 21h4" stroke-linecap="round" />
    </svg>
    """
  end

  def icone_fechar(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="20"
      height="20"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
    >
      <path d="M6 6l12 12M18 6 6 18" />
    </svg>
    """
  end

  def icone_voltar(assigns) do
    ~H"""
    <svg
      viewBox="0 0 24 24"
      width="20"
      height="20"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
    >
      <path d="M15 5l-7 7 7 7" />
    </svg>
    """
  end

  @doc """
  Estrelas de 0 a 5, de meia em meia (o StarRating.jsx).

  Sem `input`, só exibe a nota. Com `input` (o id de um campo escondido),
  vira o seletor clicável — o comportamento de mouse e teclado está em
  `assets/js/app.js` e grava o valor nesse campo.
  """
  attr :value, :any, default: 0
  attr :size, :integer, default: 32
  attr :input, :string, default: nil
  attr :score, :string, default: nil, doc: "id do elemento que mostra a nota em texto"

  def estrelas(%{input: nil} = assigns) do
    ~H"""
    <div class="stars readonly" role="img" aria-label={"#{formatar_nota(@value)} de 5 estrelas"}>
      <.estrela :for={i <- 0..4} indice={i} valor={@value} size={@size} />
    </div>
    """
  end

  def estrelas(assigns) do
    ~H"""
    <div
      class="stars"
      role="slider"
      tabindex="0"
      aria-label="Nota"
      aria-valuemin="0"
      aria-valuemax="5"
      aria-valuenow={@value}
      aria-valuetext={"#{formatar_nota(@value)} de 5 estrelas"}
      data-star-input={@input}
      data-score={@score}
    >
      <.estrela :for={i <- 0..4} indice={i} valor={@value} size={@size} />
    </div>
    """
  end

  defp estrela(assigns) do
    ~H"""
    <span class="star" data-index={@indice} style={"width:#{@size}px;height:#{@size}px"}>
      <span class="star-empty"><.svg_estrela size={@size} /></span>
      <span class="star-fill" style={"width:#{preenchimento(@valor, @indice)}%"}>
        <.svg_estrela size={@size} />
      </span>
    </span>
    """
  end

  defp svg_estrela(assigns) do
    ~H"""
    <svg viewBox="0 0 24 24" width={@size} height={@size} aria-hidden="true">
      <path d="M12 2.5l2.9 6.1 6.6.8-4.9 4.6 1.3 6.6L12 17.3l-5.9 3.3 1.3-6.6-4.9-4.6 6.6-.8z" />
    </svg>
    """
  end

  # Quanto da estrela i fica pintado (0 a 100%), igual ao React
  defp preenchimento(valor, i), do: (valor - i) |> max(0) |> min(1) |> Kernel.*(100)

  @doc "4.0 -> \"4\", 4.5 -> \"4,5\" (o toLocaleString(\"pt-BR\") do React)"
  def formatar_nota(n) when is_number(n) and n == trunc(n), do: Integer.to_string(trunc(n))
  def formatar_nota(n) when is_float(n), do: n |> Float.to_string() |> String.replace(".", ",")
  def formatar_nota(_), do: "0"

  @doc "Converte o valor de um campo de nota (número ou texto do formulário) para número."
  def nota_do_campo(%Phoenix.HTML.FormField{value: valor}), do: para_numero(valor)

  defp para_numero(n) when is_number(n), do: n

  defp para_numero(s) when is_binary(s) do
    case Float.parse(s) do
      {n, _} -> n
      :error -> 0
    end
  end

  defp para_numero(_), do: 0

  # =====================================================================
  #  Cards de livro, botão Voltar e o modal do livro (BookModal.jsx)
  # =====================================================================

  @doc """
  Card de livro. Com `href = modal_href(@caminho, livro)` abre o modal na
  própria tela (o BookCard do React); com `href = "/livros/ID"` vai para a
  página do livro (o LivroCard.jsx).
  """
  attr :livro, :map, required: true
  attr :href, :string, required: true

  def book_card(assigns) do
    ~H"""
    <.link href={@href} class="book-card">
      <div class="book-cover">
        <img :if={@livro.capa} src={@livro.capa} alt={@livro.titulo} />
      </div>
      <div class="book-info">
        <p class="book-title">{@livro.titulo}</p>
        <p class="book-author">{@livro.autor.nome}</p>
      </div>
    </.link>
    """
  end

  @doc "Caminho atual + ?livro=ID (abre o modal sem sair da tela)."
  def modal_href(caminho, livro) do
    separador = if String.contains?(caminho, "?"), do: "&", else: "?"
    caminho <> separador <> URI.encode_query(livro: livro.id)
  end

  @doc "Botão Voltar (BackButton.jsx). Sem histórico no navegador, vai para `para`."
  attr :para, :string, default: "/"

  def botao_voltar(assigns) do
    ~H"""
    <a href={@para} class="back-btn" data-voltar>
      <.icone_voltar /> Voltar
    </a>
    """
  end

  @doc """
  Botões "Lendo", "Lido" e "Quero ler" (um formulário POST cada) e, se o livro
  já está na estante, "Remover". `voltar` é a tela para onde ir depois.
  """
  attr :livro_id, :integer, required: true
  attr :item, :map, default: nil
  attr :voltar, :string, required: true

  def botoes_estante(assigns) do
    assigns =
      assign(assigns, :opcoes, [{"lendo", "Lendo"}, {"lido", "Lido"}, {"quero_ler", "Quero ler"}])

    ~H"""
    <div class="estante-acoes">
      <div :for={{status, rotulo} <- @opcoes}>
        <.form for={%{}} action={"/livros/#{@livro_id}/estante"}>
          <input type="hidden" name="status" value={status} />
          <input type="hidden" name="voltar" value={@voltar} />
          <button
            type="submit"
            class={[
              "btn",
              if(@item && to_string(@item.status) == status, do: "btn-primary", else: "btn-soft")
            ]}
            aria-pressed={to_string(@item != nil and to_string(@item.status) == status)}
          >
            {rotulo}
          </button>
        </.form>
      </div>

      <.form :if={@item} for={%{}} action={"/livros/#{@livro_id}/estante"} method="delete">
        <input type="hidden" name="voltar" value={@voltar} />
        <button type="submit" class="link-btn">Remover da estante</button>
      </.form>
    </div>
    """
  end

  @doc """
  Modal do livro (BookModal.jsx), em dois modos:
    * `:detalhes` — capa, título, autor, sinopse e botão Avaliar
    * `:avaliar`  — estrelas + resenha, com Confirmar/Cancelar

  Fechar = ir para `fechar` (a tela sem o `?livro=`). O formulário manda
  `voltar` para o controller saber para onde voltar depois de salvar.
  """
  attr :livro, :map, required: true
  attr :avaliacao, :map, default: nil
  attr :item, :map, default: nil, doc: "o livro na estante de quem está logado (ou nil)"
  attr :modo, :atom, default: :detalhes
  attr :form, Phoenix.HTML.Form, required: true
  attr :fechar, :string, required: true, doc: "URL da tela sem o modal"
  attr :detalhes_href, :string, required: true
  attr :avaliar_href, :string, required: true
  attr :link_pagina, :boolean, default: true

  def book_modal(assigns) do
    assigns = assign(assigns, :nota, nota_do_campo(assigns.form[:nota]))

    ~H"""
    <div id="modal-overlay" class="modal-overlay" data-fechar={@fechar}>
      <div class="modal" role="dialog" aria-modal="true" aria-labelledby="modal-titulo" tabindex="-1">
        <.link href={@fechar} class="modal-close" aria-label="Fechar"><.icone_fechar /></.link>

        <div class="modal-cover">
          <img :if={@livro.capa} src={@livro.capa} alt={"Capa de #{@livro.titulo}"} />
        </div>

        <div class="modal-body">
          <%= if @modo == :detalhes do %>
            <h2 id="modal-titulo" class="modal-title">{@livro.titulo}</h2>
            <p class="modal-author">{@livro.autor.nome}</p>
            <hr class="modal-divider" />
            <h3 class="modal-label">Sinopse</h3>
            <p class={["modal-synopsis", !@livro.sinopse && "empty"]}>
              {@livro.sinopse || "Sinopse ainda não cadastrada."}
            </p>
            <.link :if={@link_pagina} href={"/livros/#{@livro.id}"} class="link-btn modal-page-link">
              Ver página do livro
            </.link>

            <div :if={@avaliacao} class="my-review">
              <h3 class="modal-label">Sua avaliação</h3>
              <div class="my-review-stars">
                <.estrelas value={@avaliacao.nota} size={20} />
                <span>{formatar_nota(@avaliacao.nota)}</span>
              </div>
              <p :if={@avaliacao.resenha} class="my-review-text">“{@avaliacao.resenha}”</p>
            </div>

            <.botoes_estante livro_id={@livro.id} item={@item} voltar={@detalhes_href} />

            <div class="modal-actions">
              <%= if @avaliacao do %>
                <.link href={@avaliar_href} class="link-btn">Editar avaliação</.link>
                <.link href={@fechar} class="btn btn-primary">Publicar avaliação</.link>
              <% else %>
                <.link href={@avaliar_href} class="btn btn-primary">★ Avaliar</.link>
              <% end %>
            </div>
          <% else %>
            <.form for={@form} action={"/livros/#{@livro.id}/avaliacao"} class="review-form">
              <input type="hidden" name="voltar" value={@detalhes_href} />
              <div class="review-header">
                <%!-- Seta de voltar só na primeira avaliação; na edição basta o Cancelar --%>
                <.link :if={!@avaliacao} href={@detalhes_href} class="icon-btn" aria-label="Voltar">
                  <.icone_voltar />
                </.link>
                <div>
                  <h2 id="modal-titulo" class="modal-title small">Avaliar livro</h2>
                  <p class="modal-author">{@livro.titulo} · {@livro.autor.nome}</p>
                </div>
              </div>

              <div class="review-field">
                <span class="modal-label">Sua nota</span>
                <div class="review-stars">
                  <input
                    type="hidden"
                    id="nota"
                    name={@form[:nota].name}
                    value={if @nota > 0, do: @nota}
                  />
                  <.estrelas value={@nota} size={36} input="nota" score="nota-texto" />
                  <span class="review-score" id="nota-texto">
                    {if @nota > 0, do: formatar_nota(@nota), else: "—"}
                  </span>
                </div>
                <.erro_campo field={@form[:nota]} />
              </div>

              <label class="review-field">
                <span class="modal-label">Resenha <span class="optional">(opcional)</span></span>
                <textarea
                  id="resenha"
                  name={@form[:resenha].name}
                  rows="5"
                  maxlength="1000"
                  placeholder="O que você achou do livro?"
                >{Phoenix.HTML.Form.normalize_value("textarea", @form[:resenha].value)}</textarea>
                <span class="counter" data-contador="resenha">0/1000</span>
                <.erro_campo field={@form[:resenha]} />
              </label>

              <div class="modal-actions">
                <.link href={@detalhes_href} class="btn btn-ghost">Cancelar</.link>
                <button type="submit" class="btn btn-primary" disabled={@nota == 0}>Confirmar</button>
              </div>
            </.form>
          <% end %>
        </div>
      </div>
    </div>
    """
  end

  attr :field, Phoenix.HTML.FormField, required: true

  def erro_campo(assigns) do
    ~H"""
    <span
      :for={msg <- Enum.map(@field.errors, &WormboxdWeb.CoreComponents.translate_error/1)}
      class="field-error"
    >
      {msg}
    </span>
    """
  end

  # =====================================================================
  #  Formatação
  # =====================================================================

  @meses ~w(janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro)

  @doc "~D[1971-02-19] -> \"19 de fevereiro de 1971\" (como estava no autores.js)."
  def data_por_extenso(nil), do: nil

  def data_por_extenso(%Date{day: dia, month: mes, year: ano}) do
    dia = if dia == 1, do: "1º", else: Integer.to_string(dia)
    "#{dia} de #{Enum.at(@meses, mes - 1)} de #{ano}"
  end

  @doc "Data curta do \"Avaliado em 14/08/2026\"."
  def data_curta(%DateTime{} = dt), do: Calendar.strftime(dt, "%d/%m/%Y")
  def data_curta(%NaiveDateTime{} = dt), do: Calendar.strftime(dt, "%d/%m/%Y")
  def data_curta(_), do: nil

  @doc "Número com separador de milhar brasileiro: 1234 -> \"1.234\"."
  def milhar(n) when is_integer(n) do
    n
    |> Integer.to_string()
    |> String.reverse()
    |> String.replace(~r/(\d{3})(?=\d)/, "\\1.")
    |> String.reverse()
  end

  @doc "Média com uma casa e vírgula: 4.25 -> \"4,3\"; nil -> \"–\"."
  def media_br(nil), do: "–"

  def media_br(m),
    do:
      m
      |> Kernel.*(1.0)
      |> Float.round(1)
      |> :erlang.float_to_binary(decimals: 1)
      |> String.replace(".", ",")

  @doc """
  Prateleira (Shelf do Home.jsx / Perfil.jsx). Cada card usa `href.(livro)`:
  abrir o modal ou ir para a página do livro.
  """
  attr :titulo, :string, required: true
  attr :livros, :list, required: true
  attr :href, :any, required: true, doc: "função livro -> URL"
  attr :ver_todos, :string, default: nil, doc: "URL da página \"Ver todos\" (nil = sem o link)"
  attr :vazio, :string, default: nil

  def shelf(assigns) do
    ~H"""
    <section class="shelf">
      <div class="shelf-header">
        <h2>{@titulo}</h2>
        <.link
          :if={@ver_todos && @livros != []}
          href={@ver_todos}
          class="see-more"
          aria-label={"Ver todos: #{@titulo}"}
        >
          Ver todos <span class="see-more-arrow" aria-hidden="true">→</span>
        </.link>
      </div>
      <div :if={@livros != []} class="shelf-row">
        <.book_card :for={livro <- @livros} livro={livro} href={@href.(livro)} />
      </div>
      <p :if={@livros == [] && @vazio} class="profile-empty">{@vazio}</p>
    </section>
    """
  end

  # ---------- Notificações (modal do sino e página /notificacoes) ----------

  @doc """
  Uma notificação: foto de quem causou, a frase (montada pelo tipo) e há quanto tempo.
  Clicar leva para onde faz sentido: Amigos (amizade) ou o livro (amigo terminou).
  """
  attr :notificacao, :map, required: true

  def notificacao(assigns) do
    ~H"""
    <.link
      href={"/notificacoes/#{@notificacao.id}"}
      class={["notif-item", @notificacao.status == :nao_lido && "notif-item-nova"]}
    >
      <img
        class="notif-foto"
        src={@notificacao.ator.foto || "/images/avatar.svg"}
        alt=""
      />
      <span class="notif-texto">
        <span>
          <strong>{@notificacao.ator.nome}</strong> {notificacao_frase(@notificacao)}
        </span>
        <span class="notif-tempo">{tempo_relativo(@notificacao.inserted_at)}</span>
      </span>
      <span :if={@notificacao.status == :nao_lido} class="notif-ponto" aria-label="Não lida" />
    </.link>
    """
  end

  defp notificacao_frase(%{tipo: :pedido_amizade}), do: "te enviou um pedido de amizade."
  defp notificacao_frase(%{tipo: :amizade_aceita}), do: "aceitou seu pedido de amizade."

  defp notificacao_frase(%{tipo: :amigo_terminou_livro, livro: %{titulo: titulo}}),
    do: "terminou de ler #{titulo}."

  defp notificacao_frase(%{tipo: :amigo_terminou_livro}), do: "terminou um livro."

  def notificacao_destino(%{tipo: :amigo_terminou_livro, livro_id: id}) when not is_nil(id),
    do: "/livros/#{id}"

  def notificacao_destino(_), do: "/amigos"

  @doc "\"agora\", \"há 5 min\", \"há 3 h\", \"há 2 d\" ou a data (dd/mm/aaaa) depois de uma semana."
  def tempo_relativo(%DateTime{} = quando) do
    segundos = DateTime.diff(DateTime.utc_now(), quando)

    cond do
      segundos < 60 -> "agora"
      segundos < 3600 -> "há #{div(segundos, 60)} min"
      segundos < 86_400 -> "há #{div(segundos, 3600)} h"
      segundos < 7 * 86_400 -> "há #{div(segundos, 86_400)} d"
      true -> Calendar.strftime(quando, "%d/%m/%Y")
    end
  end
end
