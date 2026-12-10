defmodule Wormboxd.ContasFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Wormboxd.Contas` context.
  """

  import Ecto.Query

  alias Wormboxd.Contas
  alias Wormboxd.Contas.Scope

  def unique_usuario_email, do: "usuario#{System.unique_integer()}@example.com"
  def unique_usuario_username, do: "user#{System.unique_integer([:positive])}"
  def valid_usuario_password, do: "hello world!"

  # O cadastro do Wormboxd pede nome, username, telefone e senha (não só o
  # e-mail, como o phx.gen.auth gera). Os valores abaixo passam por todas as
  # validações do Usuario.registration_changeset/3.
  def valid_usuario_attributes(attrs \\ %{}) do
    Enum.into(attrs, %{
      email: unique_usuario_email(),
      nome: "Usuária #{System.unique_integer([:positive])}",
      username: unique_usuario_username(),
      telefone: "31999999999",
      password: valid_usuario_password()
    })
  end

  def unconfirmed_usuario_fixture(attrs \\ %{}) do
    {:ok, usuario} =
      attrs
      |> valid_usuario_attributes()
      |> Contas.register_usuario()

    # Como o cadastro agora exige senha, todo usuário nasce "não confirmado e
    # com senha" — e o Contas.login_usuario_by_magic_link/1 recusa essa
    # combinação (proteção contra session fixation). Zeramos o hash para manter
    # o cenário que os testes de magic link do phx.gen.auth esperam.
    # Ver a seção "Mixing magic link and password registration" de
    # `mix help phx.gen.auth`.
    usuario
    |> Ecto.Changeset.change(hashed_password: nil)
    |> Wormboxd.Repo.update!()
  end

  def usuario_fixture(attrs \\ %{}) do
    usuario = unconfirmed_usuario_fixture(attrs)

    token =
      extract_usuario_token(fn url ->
        Contas.deliver_login_instructions(usuario, url)
      end)

    {:ok, {usuario, _expired_tokens}} =
      Contas.login_usuario_by_magic_link(token)

    usuario
  end

  def usuario_scope_fixture do
    usuario = usuario_fixture()
    usuario_scope_fixture(usuario)
  end

  def usuario_scope_fixture(usuario) do
    Scope.for_usuario(usuario)
  end

  def set_password(usuario) do
    {:ok, {usuario, _expired_tokens}} =
      Contas.update_usuario_password(usuario, %{password: valid_usuario_password()})

    usuario
  end

  def extract_usuario_token(fun) do
    {:ok, captured_email} = fun.(&"[TOKEN]#{&1}[TOKEN]")
    [_, token | _] = String.split(captured_email.text_body, "[TOKEN]")
    token
  end

  def override_token_authenticated_at(token, authenticated_at) when is_binary(token) do
    Wormboxd.Repo.update_all(
      from(t in Contas.UsuarioToken,
        where: t.token == ^token
      ),
      set: [authenticated_at: authenticated_at]
    )
  end

  def generate_usuario_magic_link_token(usuario) do
    {encoded_token, usuario_token} = Contas.UsuarioToken.build_email_token(usuario, "login")
    Wormboxd.Repo.insert!(usuario_token)
    {encoded_token, usuario_token.token}
  end

  def offset_usuario_token(token, amount_to_add, unit) do
    dt = DateTime.add(DateTime.utc_now(:second), amount_to_add, unit)

    Wormboxd.Repo.update_all(
      from(ut in Contas.UsuarioToken, where: ut.token == ^token),
      set: [inserted_at: dt, authenticated_at: dt]
    )
  end
end
