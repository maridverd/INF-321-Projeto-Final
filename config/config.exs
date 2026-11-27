# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :wormboxd, :scopes,
  usuario: [
    default: true,
    module: Wormboxd.Contas.Scope,
    assign_key: :current_scope,
    access_path: [:usuario, :id],
    schema_key: :usuario_id,
    schema_type: :id,
    schema_table: :usuarios,
    test_data_fixture: Wormboxd.ContasFixtures,
    test_setup_helper: :register_and_log_in_usuario
  ]

config :wormboxd,
  ecto_repos: [Wormboxd.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :wormboxd, WormboxdWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: WormboxdWeb.ErrorHTML, json: WormboxdWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Wormboxd.PubSub,
  live_view: [signing_salt: "RMCfx982"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :wormboxd, Wormboxd.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  wormboxd: [
    args:
      ~w(js/app.js css/app.css --bundle --target=es2022 --outdir=../priv/static/assets --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
