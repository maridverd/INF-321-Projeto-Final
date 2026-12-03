defmodule WormboxdWeb.UsuarioRegistrationHTML do
  use WormboxdWeb, :html

  embed_templates "usuario_registration_html/*"

  @doc "Um campo do Cadastro com o erro do changeset embaixo (o Form.Item do antd)."
  attr :field, Phoenix.HTML.FormField, required: true
  attr :label, :string, required: true
  attr :type, :string, default: "text"
  attr :rest, :global, include: ~w(autocomplete placeholder inputmode maxlength data-telefone)

  def campo(assigns) do
    assigns =
      assign(assigns, :erro, assigns.field.errors |> Enum.map(&translate_error/1) |> List.first())

    ~H"""
    <label class={["entrada-campo", @erro && "entrada-campo--erro"]}>
      <span class="entrada-campo__label">{@label}</span>
      <span class="entrada-campo__box">
        <input
          type={@type}
          id={@field.id}
          name={@field.name}
          value={if @type != "password", do: @field.value}
          {@rest}
        />
      </span>
      <span :if={@erro} class="entrada-campo__erro">{@erro}</span>
    </label>
    """
  end
end
