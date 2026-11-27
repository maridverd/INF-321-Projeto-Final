defmodule WormboxdWeb.UsuarioSessionHTML do
  use WormboxdWeb, :html

  embed_templates "usuario_session_html/*"

  defp local_mail_adapter? do
    Application.get_env(:wormboxd, Wormboxd.Mailer)[:adapter] == Swoosh.Adapters.Local
  end
end
