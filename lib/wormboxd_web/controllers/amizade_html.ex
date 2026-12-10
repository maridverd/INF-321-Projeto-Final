defmodule WormboxdWeb.AmizadeHTML do
  use WormboxdWeb, :html

  embed_templates "amizade_html/*"

  @doc """
  Uma pessoa na tela de Amigos: foto, nome e @username, com os botões
  (o que vai dentro do componente) à direita.

  Foto e nome levam ao perfil da pessoa (/perfil/:username). Os botões ficam
  fora do link: um <form> não pode ficar dentro de um <a>.
  """
  attr :usuario, :map, required: true
  slot :inner_block

  def pessoa(assigns) do
    ~H"""
    <div class="pessoa">
      <.link
        href={~p"/perfil/#{@usuario.username}"}
        class="pessoa-link"
        aria-label={"Ver perfil de #{@usuario.nome}"}
      >
        <img
          class="pessoa-foto"
          src={@usuario.foto || ~p"/images/avatar.svg"}
          alt=""
        />
        <div class="pessoa-info">
          <p class="pessoa-nome">{@usuario.nome}</p>
          <p class="pessoa-username">@{@usuario.username}</p>
        </div>
      </.link>
      <div class="pessoa-acoes">
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end
end
