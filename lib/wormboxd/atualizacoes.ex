defmodule Wormboxd.Atualizacoes do
  @moduledoc """
  Central de atualizações em tempo real.

  Quando algo muda (uma notificação nova, uma amizade pedida, aceita ou desfeita),
  o contexto que fez a mudança chama `avisar/2` com os usuários afetados e o
  assunto. Cada usuário tem um tópico no PubSub ("usuario:ID"); o
  `WormboxdWeb.UsuarioChannel` de cada aba aberta está inscrito no tópico do seu
  usuário e repassa o aviso ao navegador, que atualiza só as partes da tela
  ligadas àquele assunto (`data-atualiza="..."` nos templates).

  Assuntos: `:notificacoes` (sino e /notificacoes) e `:amizades` (/amigos).
  """

  @pubsub Wormboxd.PubSub

  @doc "Nome do tópico de um usuário no PubSub."
  def topico(usuario_id), do: "usuario:#{usuario_id}"

  @doc """
  Avisa um ou vários usuários de que `assunto` mudou.

      avisar(marina.id, :notificacoes)
      avisar([marina.id, ana.id], :amizades)
  """
  def avisar(usuario_ids, assunto) when is_list(usuario_ids) do
    Enum.each(usuario_ids, &avisar(&1, assunto))
  end

  def avisar(usuario_id, assunto) do
    Phoenix.PubSub.broadcast(@pubsub, topico(usuario_id), {:atualizacao, assunto})
  end
end
