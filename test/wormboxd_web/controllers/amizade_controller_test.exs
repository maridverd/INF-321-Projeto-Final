defmodule WormboxdWeb.AmizadeControllerTest do
  @moduledoc """
  Testes da tela /amigos e do endpoint /amigos/sugestoes, que é o que o
  app.js chama enquanto a pessoa digita (o autocomplete de usuários).
  """
  use WormboxdWeb.ConnCase, async: true

  import Wormboxd.ContasFixtures

  alias Wormboxd.Amizades

  describe "GET /amigos/sugestoes (autocomplete)" do
    setup :register_and_log_in_usuario

    test "encontra pelo nome, mesmo com parte do nome", %{conn: conn} do
      usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})

      conn = get(conn, ~p"/amigos/sugestoes?q=mari")
      html = html_response(conn, 200)

      assert html =~ "Marina Verde"
      assert html =~ "Adicionar"
    end

    test "encontra pelo username", %{conn: conn} do
      usuario_fixture(%{nome: "Ana Beatriz", username: "anabeatriz"})

      conn = get(conn, ~p"/amigos/sugestoes?q=anabea")

      assert html_response(conn, 200) =~ "Ana Beatriz"
    end

    test "não diferencia maiúsculas de minúsculas", %{conn: conn} do
      usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})

      conn = get(conn, ~p"/amigos/sugestoes?q=MARINA")

      assert html_response(conn, 200) =~ "Marina Verde"
    end

    test "com o termo vazio não devolve ninguém", %{conn: conn} do
      usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})

      conn = get(conn, ~p"/amigos/sugestoes?q=")

      refute html_response(conn, 200) =~ "Marina Verde"
    end

    test "não devolve a própria usuária nos resultados", %{conn: conn, usuario: usuario} do
      conn = get(conn, ~p"/amigos/sugestoes?q=#{usuario.nome}")

      refute html_response(conn, 200) =~ "@#{usuario.username}"
    end

    test "avisa quando não encontra ninguém", %{conn: conn} do
      conn = get(conn, ~p"/amigos/sugestoes?q=zzzzzzzzz")

      assert html_response(conn, 200) =~ "Ninguém encontrado"
    end

    test "mostra 'Pedido enviado' no lugar de 'Adicionar' quando já pedi", %{
      conn: conn,
      usuario: eu
    } do
      outra = usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})
      {:ok, _amizade} = Amizades.create_amizade(eu.id, outra.id)

      conn = get(conn, ~p"/amigos/sugestoes?q=marina")
      html = html_response(conn, 200)

      assert html =~ "Pedido enviado"
      refute html =~ "Adicionar"
    end

    test "mostra 'Aceitar pedido' quando o pedido veio da outra pessoa", %{
      conn: conn,
      usuario: eu
    } do
      outra = usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})
      {:ok, _amizade} = Amizades.create_amizade(outra.id, eu.id)

      conn = get(conn, ~p"/amigos/sugestoes?q=marina")

      assert html_response(conn, 200) =~ "Aceitar pedido"
    end

    test "mostra 'Amigos' quando a amizade já foi aceita", %{conn: conn, usuario: eu} do
      outra = usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})
      {:ok, _amizade} = Amizades.create_amizade(outra.id, eu.id)
      {:ok, _amizade} = Amizades.aceitar(eu.id, outra.id)

      conn = get(conn, ~p"/amigos/sugestoes?q=marina")
      html = html_response(conn, 200)

      assert html =~ "Amigos"
      refute html =~ "Adicionar"
    end

    test "responde só o pedaço da lista, sem o layout da página", %{conn: conn} do
      usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})

      conn = get(conn, ~p"/amigos/sugestoes?q=marina")
      html = html_response(conn, 200)

      # o app.js troca só o innerHTML de #amigos-resultados, então a resposta
      # não pode vir embrulhada no documento inteiro
      refute html =~ "<!DOCTYPE html>"
    end
  end

  describe "GET /amigos" do
    setup :register_and_log_in_usuario

    test "abre a tela com a busca e as seções", %{conn: conn} do
      conn = get(conn, ~p"/amigos")
      html = html_response(conn, 200)

      assert html =~ "Adicionar amigos"
      assert html =~ "Pedidos de amizade"
      assert html =~ "Seus amigos"
    end

    test "lista os pedidos recebidos", %{conn: conn, usuario: eu} do
      outra = usuario_fixture(%{nome: "Marina Verde", username: "marinaverde"})
      {:ok, _amizade} = Amizades.create_amizade(outra.id, eu.id)

      conn = get(conn, ~p"/amigos")
      html = html_response(conn, 200)

      assert html =~ "Marina Verde"
      assert html =~ "Aceitar"
      assert html =~ "Recusar"
    end
  end

  describe "sem login" do
    test "o autocomplete redireciona para a tela de login", %{conn: conn} do
      conn = get(conn, ~p"/amigos/sugestoes?q=mari")

      assert redirected_to(conn) == ~p"/usuarios/log-in"
    end

    test "a tela de amigos redireciona para a tela de login", %{conn: conn} do
      conn = get(conn, ~p"/amigos")

      assert redirected_to(conn) == ~p"/usuarios/log-in"
    end
  end
end
