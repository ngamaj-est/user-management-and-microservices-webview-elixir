defmodule EnfermedadesAppWeb.EnfermedadesLiveHelper do
  @moduledoc """
  Shared query, filter, pagination, and state initialization helpers for
  `EnfermedadesLive`.
  """

  use EnfermedadesAppWeb, :verified_routes

  import Phoenix.Component, only: [assign: 2, to_form: 2]
  import Phoenix.LiveView, only: [put_flash: 3, push_patch: 2, stream: 4]

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO
  }

  alias EnfermedadesApp.Application.Enfermedades.Services.EnfermedadApplicationService
  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum

  @default_per_page 10
  @default_filters %{
    "search" => "",
    "nivel_gravedad" => "",
    "es_contagiosa" => "",
    "es_cubierta_por_pos" => "",
    "requiere_incapacidad" => "",
    "page" => 1,
    "per_page" => @default_per_page
  }
  @default_new_attrs %{
    "nombre" => "",
    "nombre_cientifico" => "",
    "nivel_gravedad" => "Leve",
    "sintomas" => "",
    "medicamentos" => "",
    "es_contagiosa" => false,
    "es_cubierta_por_pos" => false,
    "requiere_incapacidad" => false
  }

  def default_filters, do: @default_filters
  def default_new_attrs, do: @default_new_attrs

  def init_assigns(socket) do
    socket
    |> assign(
      page_title: "Enfermedades",
      active_nav: :enfermedades,
      filter_params: @default_filters,
      filter_form: to_form(@default_filters, as: :filters),
      lookup_form: to_form(%{"nombre" => ""}, as: :lookup),
      selected_enfermedad: nil,
      enfermedad_form: nil,
      form_error: nil
    )
    |> load_enfermedades()
  end

  def with_enfermedad(socket, id, on_ok) do
    case query_port().get_enfermedad_by_id(id) do
      {:ok, %EnfermedadResponseDTO{} = enfermedad} ->
        on_ok.(socket, enfermedad)

      {:error, err} ->
        socket
        |> put_flash(:error, format_error(err))
        |> push_patch(to: ~p"/enfermedades")
    end
  end

  def edit_attrs(%EnfermedadResponseDTO{} = enfermedad) do
    %{
      "nombre" => enfermedad.nombre,
      "nombre_cientifico" => enfermedad.nombre_cientifico,
      "nivel_gravedad" =>
        enfermedad.nivel_gravedad_label || NivelGravedadEnum.label(enfermedad.nivel_gravedad),
      "sintomas" => enfermedad.sintomas,
      "medicamentos" => enfermedad.medicamentos,
      "es_contagiosa" => enfermedad.es_contagiosa,
      "es_cubierta_por_pos" => enfermedad.es_cubierta_por_pos,
      "requiere_incapacidad" => enfermedad.requiere_incapacidad
    }
  end

  def apply_filters(socket, filters) do
    socket
    |> assign(filter_params: filters, filter_form: to_form(filters, as: :filters))
    |> load_enfermedades()
  end

  def load_enfermedades(socket) do
    case query_port().list_enfermedades(socket.assigns.filter_params) do
      {:ok, %EnfermedadListResponseDTO{} = res} ->
        total_pages =
          if res.total > 0 and res.per_page > 0, do: ceil(res.total / res.per_page), else: 0

        socket
        |> assign_list_meta(res.total, res.page, res.per_page, total_pages, res.items == [])
        |> stream(:enfermedades, res.items, reset: true)

      {:error, err} ->
        socket
        |> assign_list_meta(0, 1, @default_per_page, 0, true)
        |> stream(:enfermedades, [], reset: true)
        |> put_flash(:error, format_error(err))
    end
  end

  def lookup_by_nombre(socket, nombre) do
    case query_port().get_enfermedad_by_nombre(nombre) do
      {:ok, %EnfermedadResponseDTO{id: id}} ->
        socket
        |> assign(lookup_form: to_form(%{"nombre" => ""}, as: :lookup))
        |> push_patch(to: ~p"/enfermedades/#{id}")

      {:error, err} ->
        socket
        |> assign(lookup_form: to_form(%{"nombre" => nombre}, as: :lookup))
        |> put_flash(:error, format_error(err))
    end
  end

  def parse_int(val, _default) when is_integer(val), do: val

  def parse_int(val, default) when is_binary(val) do
    with({parsed, ""} <- Integer.parse(val), do: parsed, else: (_ -> default))
  end

  def parse_int(_val, default), do: default

  def format_error(err) when is_exception(err), do: Exception.message(err)
  def format_error(err) when is_binary(err), do: err
  def format_error(_), do: "Ocurrió un error al procesar la operación."

  defp assign_list_meta(socket, total, page, per_page, total_pages, empty?) do
    assign(socket,
      total_count: total,
      page: page,
      per_page: per_page,
      total_pages: total_pages,
      enfermedades_empty?: empty?
    )
  end

  defp query_port do
    Application.get_env(:enfermedades_app, :enfermedad_query_port, EnfermedadApplicationService)
  end
end
