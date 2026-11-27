defmodule WormboxdWeb.PageController do
  use WormboxdWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
