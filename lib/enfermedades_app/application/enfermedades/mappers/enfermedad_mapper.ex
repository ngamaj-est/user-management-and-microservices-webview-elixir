defmodule EnfermedadesApp.Application.Enfermedades.Mappers.EnfermedadMapper do
  @moduledoc """
  Bidirectional mapper between `Enfermedad` domain entities and Application CRUDL DTOs.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.{
    CreateEnfermedadDTO,
    EnfermedadListResponseDTO,
    EnfermedadResponseDTO,
    ListEnfermedadesQueryDTO,
    UpdateEnfermedadDTO
  }

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.InvalidEnfermedadDataException
  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @doc """
  Maps external params into a `CreateEnfermedadDTO`.
  """
  @spec to_create_dto(map() | term()) :: CreateEnfermedadDTO.t()
  def to_create_dto(params), do: CreateEnfermedadDTO.from_params(params)

  @doc """
  Maps external params into an `UpdateEnfermedadDTO`.
  """
  @spec to_update_dto(map() | term()) :: UpdateEnfermedadDTO.t()
  def to_update_dto(params), do: UpdateEnfermedadDTO.from_params(params)

  @doc """
  Maps external query params into a `ListEnfermedadesQueryDTO`.
  """
  @spec to_list_query_dto(map() | term()) :: ListEnfermedadesQueryDTO.t()
  def to_list_query_dto(params), do: ListEnfermedadesQueryDTO.from_params(params)

  @doc """
  Builds a validated `Enfermedad` domain entity from a `CreateEnfermedadDTO`.
  """
  @spec to_domain(CreateEnfermedadDTO.t(), map()) ::
          {:ok, Enfermedad.t()} | {:error, %InvalidEnfermedadDataException{}}
  def to_domain(%CreateEnfermedadDTO{} = dto, extra_attrs \\ %{}) when is_map(extra_attrs) do
    dto
    |> to_create_attrs()
    |> Map.merge(extra_attrs)
    |> Enfermedad.create()
  end

  @doc """
  Extracts domain creation attributes from a `CreateEnfermedadDTO`.
  """
  @spec to_create_attrs(CreateEnfermedadDTO.t()) :: map()
  def to_create_attrs(%CreateEnfermedadDTO{} = dto) do
    %{
      nombre: dto.nombre,
      nombre_cientifico: dto.nombre_cientifico,
      nivel_gravedad: dto.nivel_gravedad,
      sintomas: dto.sintomas,
      medicamentos: dto.medicamentos,
      es_contagiosa: dto.es_contagiosa,
      es_cubierta_por_pos: dto.es_cubierta_por_pos,
      requiere_incapacidad: dto.requiere_incapacidad
    }
  end

  @doc """
  Extracts domain update attributes from an `UpdateEnfermedadDTO`, merging optional overrides.
  """
  @spec to_update_attrs(UpdateEnfermedadDTO.t(), map()) :: map()
  def to_update_attrs(%UpdateEnfermedadDTO{} = dto, extra_attrs \\ %{})
      when is_map(extra_attrs) do
    dto
    |> UpdateEnfermedadDTO.to_domain_attrs()
    |> Map.merge(extra_attrs)
  end

  @doc """
  Applies an `UpdateEnfermedadDTO` onto an existing `Enfermedad` entity.
  """
  @spec apply_update(Enfermedad.t(), UpdateEnfermedadDTO.t(), map()) ::
          {:ok, Enfermedad.t()} | {:error, %InvalidEnfermedadDataException{}}
  def apply_update(%Enfermedad{} = enfermedad, %UpdateEnfermedadDTO{} = dto, extra_attrs \\ %{})
      when is_map(extra_attrs) do
    Enfermedad.update(enfermedad, to_update_attrs(dto, extra_attrs))
  end

  @doc """
  Converts a `ListEnfermedadesQueryDTO` into repository filter options.
  """
  @spec to_list_filters(ListEnfermedadesQueryDTO.t()) :: map()
  def to_list_filters(%ListEnfermedadesQueryDTO{} = dto) do
    ListEnfermedadesQueryDTO.to_filters(dto)
  end

  @doc """
  Maps an `Enfermedad` domain entity into an `EnfermedadResponseDTO`.
  """
  @spec to_response(Enfermedad.t()) :: EnfermedadResponseDTO.t()
  def to_response(%Enfermedad{} = enfermedad), do: EnfermedadResponseDTO.from_domain(enfermedad)

  @doc """
  Maps a list of `Enfermedad` domain entities into a list of `EnfermedadResponseDTO` structs.
  """
  @spec to_response_list([Enfermedad.t()]) :: [EnfermedadResponseDTO.t()]
  def to_response_list(enfermedades) when is_list(enfermedades) do
    EnfermedadResponseDTO.from_domain_list(enfermedades)
  end

  @doc """
  Maps a list of `Enfermedad` domain entities and pagination metadata into an
  `EnfermedadListResponseDTO`.
  """
  @spec to_list_response([Enfermedad.t()], keyword() | map()) :: EnfermedadListResponseDTO.t()
  def to_list_response(enfermedades, meta \\ [])
      when is_list(enfermedades) and (is_list(meta) or is_map(meta)) do
    EnfermedadListResponseDTO.from_domain(enfermedades, meta)
  end

  @doc """
  Converts a response DTO into a plain map for adapter serialization.
  """
  @spec to_map(EnfermedadResponseDTO.t() | EnfermedadListResponseDTO.t()) :: map()
  def to_map(%EnfermedadResponseDTO{} = dto), do: EnfermedadResponseDTO.to_map(dto)
  def to_map(%EnfermedadListResponseDTO{} = dto), do: EnfermedadListResponseDTO.to_map(dto)
end
