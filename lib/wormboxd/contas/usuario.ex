defmodule Wormboxd.Contas.Usuario do
  use Ecto.Schema
  import Ecto.Changeset

  schema "usuarios" do
    field :email, :string
    field :password, :string, virtual: true, redact: true
    field :hashed_password, :string, redact: true
    field :confirmed_at, :utc_datetime
    field :authenticated_at, :utc_datetime, virtual: true

    # Perfil (Cadastro e Configurações)
    field :nome, :string
    field :username, :string
    field :telefone, :string
    field :bio, :string
    field :foto, :string

    has_many :estante, Wormboxd.Estantes.ItemEstante
    has_many :avaliacoes, Wormboxd.Avaliacoes.Avaliacao

    timestamps(type: :utc_datetime)
  end

  @doc """
  A usuario changeset for registering or changing the email.

  It requires the email to change otherwise an error is added.

  ## Options

    * `:validate_unique` - Set to false if you don't want to validate the
      uniqueness of the email, useful when displaying live validations.
      Defaults to `true`.
  """
  def email_changeset(usuario, attrs, opts \\ []) do
    usuario
    |> cast(attrs, [:email])
    |> validate_email(opts)
  end

  @doc """
  Cadastro (tela Cadastro): nome, username, e-mail, telefone e senha com confirmação.
  Reaproveita as regras de e-mail e senha do phx.gen.auth.
  """
  def registration_changeset(usuario, attrs, opts \\ []) do
    usuario
    |> email_changeset(attrs, opts)
    |> perfil_changeset(attrs)
    |> validate_required([:telefone], message: "Informe seu telefone.")
    |> cast(attrs, [:password])
    |> validate_confirmation(:password, message: "As senhas não coincidem.")
    |> validate_password(opts)
  end

  @doc """
  Perfil (tela Configurações): as mesmas regras do validar() do React.
  O e-mail fica de fora: trocá-lo passa pela confirmação do phx.gen.auth.
  """
  def perfil_changeset(usuario, attrs) do
    usuario
    |> cast(attrs, [:nome, :username, :telefone, :bio, :foto])
    |> update_change(:nome, &(&1 && String.trim(&1)))
    |> update_change(:username, &(&1 && &1 |> String.replace(~r/\s/, "") |> String.downcase()))
    # guarda só os dígitos: "(31) 99999-9999" -> "31999999999"
    |> update_change(:telefone, &(&1 && String.replace(&1, ~r/\D/, "")))
    |> validate_required([:nome], message: "Informe um nome com pelo menos 2 letras.")
    |> validate_required([:username], message: "Use de 3 a 20 letras, números, _ ou .")
    |> validate_length(:nome, min: 2, message: "Informe um nome com pelo menos 2 letras.")
    |> validate_format(:username, ~r/^[a-z0-9_.]{3,20}$/,
      message: "Use de 3 a 20 letras, números, _ ou ."
    )
    |> validate_format(:telefone, ~r/^\d{10,11}$/, message: "Telefone inválido.")
    |> validate_length(:bio, max: 160, message: "A bio pode ter no máximo 160 caracteres.")
    |> unsafe_validate_unique(:username, Wormboxd.Repo,
      message: "Esse nome de usuário já está em uso."
    )
    |> unique_constraint(:username, message: "Esse nome de usuário já está em uso.")
    |> validar_foto(attrs)
  end

  # O controller marca "foto_invalida" quando o arquivo enviado não é imagem
  defp validar_foto(changeset, %{"foto_invalida" => true}),
    do: add_error(changeset, :foto, "Escolha um arquivo de imagem.")

  defp validar_foto(changeset, _attrs), do: changeset

  defp validate_email(changeset, opts) do
    changeset =
      changeset
      |> validate_required([:email])
      |> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+$/, message: "E-mail inválido.")
      |> validate_length(:email, max: 160)

    if Keyword.get(opts, :validate_unique, true) do
      changeset
      |> unsafe_validate_unique(:email, Wormboxd.Repo)
      |> unique_constraint(:email)
      |> validate_email_changed()
    else
      changeset
    end
  end

  defp validate_email_changed(changeset) do
    if get_field(changeset, :email) && get_change(changeset, :email) == nil do
      add_error(changeset, :email, "O e-mail é o mesmo de antes.")
    else
      changeset
    end
  end

  @doc """
  A usuario changeset for changing the password.

  It is important to validate the length of the password, as long passwords may
  be very expensive to hash for certain algorithms.

  ## Options

    * `:hash_password` - Hashes the password so it can be stored securely
      in the database and ensures the password field is cleared to prevent
      leaks in the logs. If password hashing is not needed and clearing the
      password field is not desired (like when using this changeset for
      validations on a LiveView form), this option can be set to `false`.
      Defaults to `true`.
  """
  def password_changeset(usuario, attrs, opts \\ []) do
    usuario
    |> cast(attrs, [:password])
    |> validate_confirmation(:password, message: "As senhas não coincidem.")
    |> validate_password(opts)
  end

  defp validate_password(changeset, opts) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password,
      min: 12,
      message: "A senha precisa ter pelo menos 12 caracteres."
    )
    |> validate_length(:password,
      max: 72,
      message: "A senha pode ter no máximo 72 caracteres."
    )
    # Examples of additional password validation:
    # |> validate_format(:password, ~r/[a-z]/, message: "at least one lower case character")
    # |> validate_format(:password, ~r/[A-Z]/, message: "at least one upper case character")
    # |> validate_format(:password, ~r/[!?@#$%^&*_0-9]/, message: "at least one digit or punctuation character")
    |> maybe_hash_password(opts)
  end

  defp maybe_hash_password(changeset, opts) do
    hash_password? = Keyword.get(opts, :hash_password, true)
    password = get_change(changeset, :password)

    if hash_password? && password && changeset.valid? do
      changeset
      # Hashing could be done with `Ecto.Changeset.prepare_changes/2`, but that
      # would keep the database transaction open longer and hurt performance.
      |> put_change(:hashed_password, Pbkdf2.hash_pwd_salt(password))
      |> delete_change(:password)
    else
      changeset
    end
  end

  @doc """
  Confirms the account by setting `confirmed_at`.
  """
  def confirm_changeset(usuario) do
    now = DateTime.utc_now(:second)
    change(usuario, confirmed_at: now)
  end

  @doc """
  Verifies the password.

  If there is no usuario or the usuario doesn't have a password, we call
  `Pbkdf2.no_user_verify/0` to avoid timing attacks.
  """
  def valid_password?(%Wormboxd.Contas.Usuario{hashed_password: hashed_password}, password)
      when is_binary(hashed_password) and byte_size(password) > 0 do
    Pbkdf2.verify_pass(password, hashed_password)
  end

  def valid_password?(_, _) do
    Pbkdf2.no_user_verify()
    false
  end
end
