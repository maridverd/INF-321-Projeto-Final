defmodule WormboxdWeb.ConfiguracoesHTML do
  @moduledoc "Tela de Configurações. O `campo/1` é o componente Campo do Configuracoes.jsx."
  use WormboxdWeb, :html

  embed_templates "configuracoes_html/*"

  attr :field, Phoenix.HTML.FormField, required: true
  attr :label, :string, required: true
  attr :dica, :string, default: nil
  slot :inner_block, required: true

  def campo(assigns) do
    assigns =
      assign(assigns, :erro, assigns.field.errors |> Enum.map(&translate_error/1) |> List.first())

    ~H"""
    <div class={["field", @erro && "has-error"]}>
      <label for={@field.id}>{@label}</label>
      {render_slot(@inner_block)}
      <span :if={@erro} class="field-error" id={"#{@field.id}-erro"}>{@erro}</span>
      <span :if={!@erro && @dica} class="field-hint">{@dica}</span>
    </div>
    """
  end

  def erro_foto(form) do
    case form[:foto].errors do
      [erro | _] -> translate_error(erro)
      [] -> nil
    end
  end
end
