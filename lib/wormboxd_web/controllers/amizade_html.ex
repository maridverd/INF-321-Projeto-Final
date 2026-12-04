defmodule WormboxdWeb.AmizadeHTML do
  use WormboxdWeb, :html

  embed_templates "amizade_html/*"

  @doc """
  Uma pessoa na tela de Amigos: foto, nome e @username, com os botões
  (o que vai dentro do componente) à direita.
  """
  attr :usuario, :map, required: true
  slot :inner_block

  def pessoa(assigns) do
    ~H"""
    <div class="pessoa">
      <img
        class="pessoa-foto"
        src={@usuario.foto || ~p"/images/avatar.svg"}
        alt={"Foto de #{@usuario.nome}"}
      />
      <div class="pessoa-info">
        <p class="pessoa-nome">{@usuario.nome}</p>
        <p class="pessoa-username">@{@usuario.username}</p>
      </div>
      <div class="pessoa-acoes">
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end
end
