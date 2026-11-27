defmodule Wormboxd.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      WormboxdWeb.Telemetry,
      Wormboxd.Repo,
      {DNSCluster, query: Application.get_env(:wormboxd, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Wormboxd.PubSub},
      # Start a worker by calling: Wormboxd.Worker.start_link(arg)
      # {Wormboxd.Worker, arg},
      # Start to serve requests, typically the last entry
      WormboxdWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Wormboxd.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    WormboxdWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
