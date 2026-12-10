defmodule WormboxdWeb.Router do
  use WormboxdWeb, :router

  import WormboxdWeb.UsuarioAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {WormboxdWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_usuario
    plug :contar_notificacoes
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  # Telas do app (as rotas do App.jsx do React): só para quem está logado.
  # Sem login, o require_authenticated_usuario manda para /usuarios/log-in.
  scope "/", WormboxdWeb do
    pipe_through [:browser, :require_authenticated_usuario]

    get "/", HomeController, :index
    get "/prateleiras/lendo-agora", PrateleiraController, :lendo_agora
    get "/prateleiras/recomendados", PrateleiraController, :recomendados
    get "/livros/:id", LivroController, :show
    post "/livros/:id/avaliacao", AvaliacaoController, :salvar
    put "/livros/:id/avaliacao", AvaliacaoController, :salvar
    post "/livros/:id/estante", EstanteController, :salvar
    delete "/livros/:id/estante", EstanteController, :remover
    put "/livros/:id/progresso", EstanteController, :progresso
    get "/autores/:slug", AutorController, :show
    get "/perfil", PerfilController, :show
    # perfil de outra pessoa (só leitura), aberto pela tela de Amigos
    get "/perfil/:username", PerfilController, :outro
    get "/pesquisa", PesquisaController, :index
    # painel de sugestões da barra de pesquisa (o app.js pede enquanto a pessoa digita)
    get "/pesquisa/sugestoes", SugestaoController, :index

    get "/amigos", AmizadeController, :index
    get "/amigos/sugestoes", AmizadeController, :sugestoes

    get "/notificacoes", NotificacaoController, :index
    get "/notificacoes/:id", NotificacaoController, :show
    put "/notificacoes/lidas", NotificacaoController, :update

    scope "/usuarios/:usuario_id" do
      resources "/amizade", AmizadeController, singleton: true, only: [:create, :update, :delete]
    end

    get "/configuracoes", ConfiguracoesController, :edit
    put "/configuracoes", ConfiguracoesController, :update
  end

  # Other scopes may use custom stacks.
  # scope "/api", WormboxdWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:wormboxd, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: WormboxdWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  ## Authentication routes

  scope "/", WormboxdWeb do
    pipe_through [:browser, :redirect_if_usuario_is_authenticated]

    get "/usuarios/register", UsuarioRegistrationController, :new
    post "/usuarios/register", UsuarioRegistrationController, :create
  end

  scope "/", WormboxdWeb do
    pipe_through [:browser, :require_authenticated_usuario]

    get "/usuarios/settings", UsuarioSettingsController, :edit
    put "/usuarios/settings", UsuarioSettingsController, :update
    get "/usuarios/settings/confirm-email/:token", UsuarioSettingsController, :confirm_email
  end

  scope "/", WormboxdWeb do
    pipe_through [:browser]

    get "/usuarios/log-in", UsuarioSessionController, :new
    get "/usuarios/log-in/:token", UsuarioSessionController, :confirm
    post "/usuarios/log-in", UsuarioSessionController, :create
    delete "/usuarios/log-out", UsuarioSessionController, :delete
  end

  # Coloca no current_scope quantas notificações não lidas o usuário tem e as
  # 5 mais recentes, para o sino e o modal do header em qualquer tela.
  # Sem login, não faz nada.
  defp contar_notificacoes(conn, _opts) do
    case conn.assigns.current_scope do
      %{usuario: %{id: id}} = scope ->
        scope = %{
          scope
          | notificacoes_nao_lidas: Wormboxd.Notificacoes.contar_nao_lidas(id),
            notificacoes_recentes: Wormboxd.Notificacoes.listar(id, 5)
        }

        assign(conn, :current_scope, scope)

      _ ->
        conn
    end
  end
end
