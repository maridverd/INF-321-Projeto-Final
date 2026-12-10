defmodule Wormboxd.AmizadesTest do
  @moduledoc """
  Testes do contexto de amizades: pedido, aceite, remoção e o mapa de status
  que a tela /amigos usa para decidir qual botão mostrar em cada pessoa.
  """
  use Wormboxd.DataCase, async: true

  import Wormboxd.ContasFixtures

  alias Wormboxd.Amizades
  alias Wormboxd.Notificacoes

  describe "create_amizade/2" do
    test "cria o pedido com status pendente" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      assert {:ok, amizade} = Amizades.create_amizade(eu.id, outra.id)
      assert amizade.status == :pendente
      assert amizade.solicitante_id == eu.id
      assert amizade.destinatario_id == outra.id
    end

    test "notifica apenas o destinatário" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      assert {:ok, _amizade} = Amizades.create_amizade(eu.id, outra.id)

      assert Notificacoes.contar_nao_lidas(outra.id) == 1
      assert Notificacoes.contar_nao_lidas(eu.id) == 0
    end

    test "não deixa mandar dois pedidos para a mesma pessoa" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      assert {:ok, _amizade} = Amizades.create_amizade(eu.id, outra.id)
      assert {:error, changeset} = Amizades.create_amizade(eu.id, outra.id)

      assert "Você já mandou um pedido para essa pessoa." in errors_on(changeset).solicitante_id
    end

    test "não deixa pedir amizade para si mesma" do
      eu = usuario_fixture()

      assert {:error, changeset} = Amizades.create_amizade(eu.id, eu.id)
      refute changeset.valid?
    end
  end

  describe "pedidos_recebidos/1" do
    test "lista os pedidos pendentes recebidos, com o solicitante carregado" do
      eu = usuario_fixture()
      outra = usuario_fixture(%{nome: "Marina Verde"})

      {:ok, _amizade} = Amizades.create_amizade(outra.id, eu.id)

      assert [pedido] = Amizades.pedidos_recebidos(eu.id)
      assert pedido.solicitante.id == outra.id
      assert pedido.solicitante.nome == "Marina Verde"
    end

    test "não lista os pedidos que eu mesma enviei" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      {:ok, _amizade} = Amizades.create_amizade(eu.id, outra.id)

      assert Amizades.pedidos_recebidos(eu.id) == []
    end

    test "não lista pedidos que já foram aceitos" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      {:ok, _amizade} = Amizades.create_amizade(outra.id, eu.id)
      {:ok, _amizade} = Amizades.aceitar(eu.id, outra.id)

      assert Amizades.pedidos_recebidos(eu.id) == []
    end
  end

  describe "aceitar/2" do
    test "muda o status para aceita e notifica quem pediu" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      {:ok, _amizade} = Amizades.create_amizade(outra.id, eu.id)
      assert {:ok, amizade} = Amizades.aceitar(eu.id, outra.id)
      assert amizade.status == :aceita

      # a notificação do aceite chega para quem mandou o pedido
      assert Notificacoes.contar_nao_lidas(outra.id) == 1
    end

    test "devolve :nao_encontrado quando não existe pedido pendente" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      assert {:error, :nao_encontrado} = Amizades.aceitar(eu.id, outra.id)
    end

    test "não deixa aceitar um pedido que eu mesma enviei" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      {:ok, _amizade} = Amizades.create_amizade(eu.id, outra.id)

      # quem aceita tem que ser o destinatário, não o solicitante
      assert {:error, :nao_encontrado} = Amizades.aceitar(eu.id, outra.id)
    end
  end

  describe "listar_amigos/1" do
    test "devolve o outro lado da amizade, não importa quem pediu" do
      eu = usuario_fixture()
      quem_pediu = usuario_fixture(%{nome: "Quem Pediu"})
      quem_recebeu = usuario_fixture(%{nome: "Quem Recebeu"})

      # eu recebi o pedido desta
      {:ok, _amizade} = Amizades.create_amizade(quem_pediu.id, eu.id)
      {:ok, _amizade} = Amizades.aceitar(eu.id, quem_pediu.id)

      # e eu pedi para esta outra
      {:ok, _amizade} = Amizades.create_amizade(eu.id, quem_recebeu.id)
      {:ok, _amizade} = Amizades.aceitar(quem_recebeu.id, eu.id)

      nomes = eu.id |> Amizades.listar_amigos() |> Enum.map(& &1.nome) |> Enum.sort()
      assert nomes == ["Quem Pediu", "Quem Recebeu"]
    end

    test "não inclui pedidos que ainda estão pendentes" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      {:ok, _amizade} = Amizades.create_amizade(eu.id, outra.id)

      assert Amizades.listar_amigos(eu.id) == []
    end
  end

  describe "status_com/2" do
    test "devolve mapa vazio quando a lista de ids é vazia" do
      eu = usuario_fixture()

      assert Amizades.status_com(eu.id, []) == %{}
    end

    test "marca :enviado, :recebido, :amigos e deixa fora quem não tem relação" do
      eu = usuario_fixture()
      enviei = usuario_fixture()
      recebi = usuario_fixture()
      amiga = usuario_fixture()
      estranha = usuario_fixture()

      {:ok, _amizade} = Amizades.create_amizade(eu.id, enviei.id)
      {:ok, _amizade} = Amizades.create_amizade(recebi.id, eu.id)
      {:ok, _amizade} = Amizades.create_amizade(amiga.id, eu.id)
      {:ok, _amizade} = Amizades.aceitar(eu.id, amiga.id)

      ids = [enviei.id, recebi.id, amiga.id, estranha.id]
      status = Amizades.status_com(eu.id, ids)

      assert status[enviei.id] == :enviado
      assert status[recebi.id] == :recebido
      assert status[amiga.id] == :amigos
      refute Map.has_key?(status, estranha.id)
    end
  end

  describe "remover/2" do
    test "apaga a amizade seja quem for que tenha pedido" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      {:ok, _amizade} = Amizades.create_amizade(outra.id, eu.id)
      {:ok, _amizade} = Amizades.aceitar(eu.id, outra.id)

      assert {1, nil} = Amizades.remover(eu.id, outra.id)
      assert Amizades.listar_amigos(eu.id) == []
      assert Amizades.status_com(eu.id, [outra.id]) == %{}
    end

    test "não reclama quando não existe amizade para apagar" do
      eu = usuario_fixture()
      outra = usuario_fixture()

      assert {0, nil} = Amizades.remover(eu.id, outra.id)
    end
  end
end
