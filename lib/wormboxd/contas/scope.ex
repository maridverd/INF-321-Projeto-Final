defmodule Wormboxd.Contas.Scope do
  @moduledoc """
  Defines the scope of the caller to be used throughout the app.

  The `Wormboxd.Contas.Scope` allows public interfaces to receive
  information about the caller, such as if the call is initiated from an
  end-user, and if so, which user. Additionally, such a scope can carry fields
  such as "super user" or other privileges for use in authorization checks,
  or to ensure specific code paths can only be accessed for a given scope.

  It is useful for logging as well as for scoping pubsub subscriptions and
  broadcasts when a caller subscribes to an interface or performs a particular
  action.

  Feel free to extend the fields on this struct to fit the needs of
  growing application requirements.
  """

  alias Wormboxd.Contas.Usuario

  # notificacoes_*: preenchidos pelo plug :contar_notificacoes do router (sino e modal)
  defstruct usuario: nil, notificacoes_nao_lidas: 0, notificacoes_recentes: []

  @doc """
  Creates a scope for the given usuario.

  Returns nil if no usuario is given.
  """
  def for_usuario(%Usuario{} = usuario) do
    %__MODULE__{usuario: usuario}
  end

  def for_usuario(nil), do: nil
end
