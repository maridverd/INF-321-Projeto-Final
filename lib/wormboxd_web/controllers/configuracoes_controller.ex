defmodule WormboxdWeb.ConfiguracoesController do
  @moduledoc "Tela de Configurações / Editar Perfil (Configuracoes.jsx)."
  use WormboxdWeb, :controller

  # to_form/2 vem do Phoenix.Component; controllers não o importam por padrão
  import Phoenix.Component, only: [to_form: 2]

  alias Wormboxd.Contas

  def edit(conn, _params) do
    render_form(conn, Contas.change_perfil(conn.assigns.current_scope.usuario), false)
  end

  def update(conn, %{"usuario" => params}) do
    params = params |> remover_foto() |> salvar_foto()

    case Contas.update_perfil(conn.assigns.current_scope.usuario, params) do
      {:ok, _usuario} ->
        conn
        |> put_flash(:salvo, "true")
        |> redirect(to: ~p"/configuracoes")

      {:error, changeset} ->
        # Com erro, os botões já começam habilitados: o formulário tem mudanças não salvas
        render_form(conn, changeset, true)
    end
  end

  defp render_form(conn, changeset, alterado) do
    render(conn, :edit,
      page_title: "Configurações",
      form: to_form(changeset, as: :usuario),
      alterado: alterado
    )
  end

  # Botão "Remover" envia usuario[remover_foto]=true
  defp remover_foto(%{"remover_foto" => "true"} = params), do: Map.put(params, "foto", nil)
  defp remover_foto(params), do: params

  # O arquivo chega como %Plug.Upload{} (por isso o formulário é multipart).
  # Copiamos para priv/static/uploads e guardamos só o caminho no banco.
  defp salvar_foto(
         %{"arquivo_foto" => %Plug.Upload{content_type: "image/" <> _} = upload} = params
       ) do
    nome = "#{System.unique_integer([:positive])}#{Path.extname(upload.filename)}"
    destino = Path.join([:code.priv_dir(:wormboxd), "static", "uploads", nome])
    File.mkdir_p!(Path.dirname(destino))
    File.cp!(upload.path, destino)
    Map.put(params, "foto", "/uploads/#{nome}")
  end

  defp salvar_foto(%{"arquivo_foto" => %Plug.Upload{}} = params),
    do: Map.put(params, "foto_invalida", true)

  defp salvar_foto(params), do: params
end
