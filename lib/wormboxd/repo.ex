defmodule Wormboxd.Repo do
  use Ecto.Repo,
    otp_app: :wormboxd,
    adapter: Ecto.Adapters.Postgres
end
