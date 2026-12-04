defmodule WormboxdWeb.Layouts do
  @moduledoc """
  Layouts do wormboxd. O `root.html.heex` é o esqueleto HTML; o `app/1` é a
  estrutura comum das telas logadas (o Layout.jsx do React): Sidebar à
  esquerda, Header no topo e a página no lugar do `inner_block` (o `<Outlet />`).
  Login e Cadastro não usam o `app/1`: são telas inteiras, como no React.
  """
  use WormboxdWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, required: true
  attr :current_scope, :map, default: nil

  attr :pagina, :atom,
    default: nil,
    doc: ":inicio, :perfil, :amigos ou :configuracoes — marca o item ativo da sidebar"

  attr :busca, :string,
    default: "",
    doc: "texto que aparece na barra de pesquisa (na tela Pesquisa)"

  slot :inner_block, required: true

  def app(assigns) do
    assigns = assign(assigns, :usuario, assigns.current_scope && assigns.current_scope.usuario)

    ~H"""
    <div class="page">
      <.sidebar pagina={@pagina} />
      <main class="content">
        <.cabecalho
          usuario={@usuario}
          busca={@busca}
          notificacoes={@current_scope && @current_scope.notificacoes_nao_lidas}
          recentes={(@current_scope && @current_scope.notificacoes_recentes) || []}
        />
        {render_slot(@inner_block)}
      </main>
    </div>
    <.flash_group flash={@flash} />
    """
  end

  # Sidebar.jsx — o item da página atual ganha a classe "active"
  attr :pagina, :atom, default: nil

  defp sidebar(assigns) do
    ~H"""
    <nav class="sidebar">
      <.link
        href={~p"/"}
        class={["sidebar-btn", @pagina == :inicio && "active"]}
        aria-label="Início"
        title="Início"
      >
        <.icone_inicio />
      </.link>
      <.link
        href={~p"/perfil"}
        class={["sidebar-btn", @pagina == :perfil && "active"]}
        aria-label="Perfil"
        title="Perfil"
      >
        <.icone_perfil />
      </.link>
      <.link
        href={~p"/amigos"}
        class={["sidebar-btn", @pagina == :amigos && "active"]}
        aria-label="Amigos"
        title="Amigos"
      >
        <.icone_amigos />
      </.link>
      <.link
        href={~p"/configuracoes"}
        class={["sidebar-btn", @pagina == :configuracoes && "active"]}
        aria-label="Configurações"
        title="Configurações"
      >
        <.icone_configuracoes />
      </.link>
    </nav>
    """
  end

  # Header.jsx + SearchBar.jsx. A busca vai para /pesquisa?q=... (o app.js guarda
  # as buscas recentes no navegador, como o buscasRecentes.js do React).
  attr :usuario, :map, default: nil
  attr :busca, :string, default: ""
  attr :notificacoes, :integer, default: 0
  attr :recentes, :list, default: []

  defp cabecalho(assigns) do
    ~H"""
    <header class="header">
      <.link href={~p"/"} class="logo-slot" aria-label="Início">
        <img src={~p"/images/wormbox.svg"} alt="wormboxd" />
      </.link>

      <form class="search" role="search" action={~p"/pesquisa"} method="get" data-busca>
        <input
          type="text"
          name="q"
          value={@busca}
          placeholder="Pesquisar..."
          aria-label="Pesquisar"
          autocomplete="off"
          role="combobox"
          aria-autocomplete="list"
          aria-expanded="false"
          aria-controls="busca-sugestoes"
        />
        <button type="submit" class="search-btn" aria-label="Buscar"><.icone_busca /></button>
        <%!-- sugestões enquanto digita: o app.js preenche com GET /pesquisa/sugestoes --%>
        <div id="busca-sugestoes" class="busca-painel" role="listbox" hidden data-sugestoes></div>
      </form>

      <div :if={@usuario} class="user">
        <.link href={~p"/perfil"} class="avatar" aria-label="Meu perfil">
          <img src={@usuario.foto || ~p"/images/avatar.svg"} alt={@usuario.nome} />
        </.link>
        <span class="user-name">{@usuario.nome}</span>
        <%!-- Sino: <details> abre e fecha o modal sem JS; o app.js só fecha ao clicar fora / Esc --%>
        <details class="notif" data-notificacoes id="sino" data-atualiza="notificacoes">
          <summary class="bell" aria-label="Notificações">
            <.icone_sino />
            <span :if={@notificacoes > 0} class="bell-badge">{@notificacoes}</span>
          </summary>

          <div class="notif-painel" role="dialog" aria-label="Notificações">
            <div class="notif-topo">
              <h2>Notificações</h2>
              <.form
                :if={@notificacoes > 0}
                for={%{}}
                action={~p"/notificacoes/lidas"}
                method="put"
              >
                <button class="link-btn notif-marcar">Marcar todas como lidas</button>
              </.form>
            </div>

            <div :if={@recentes != []} class="notif-lista">
              <.notificacao :for={n <- @recentes} notificacao={n} />
            </div>
            <p :if={@recentes == []} class="notif-vazio">Nada por aqui ainda.</p>

            <.link href={~p"/notificacoes"} class="notif-ver-todas">Ver todas</.link>
          </div>
        </details>
        <.link href={~p"/usuarios/log-out"} method="delete" class="btn btn-ghost">Sair</.link>
      </div>
    </header>
    """
  end

  @doc "Mensagens flash de :info e :error (estilo em .flash no app.css)."
  attr :flash, :map, required: true
  attr :id, :string, default: "flash-group"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} class="flash-group" aria-live="polite">
      <p :if={msg = Phoenix.Flash.get(@flash, :info)} class="flash flash-info" role="status">{msg}</p>
      <p :if={msg = Phoenix.Flash.get(@flash, :error)} class="flash flash-error" role="alert">
        {msg}
      </p>
    </div>
    """
  end
end
