defmodule EnfermedadesApp.Application.Enfermedades.DTOs.UpdateEnfermedadDTO do
  @moduledoc """
  Input DTO carrying partial attributes to update an existing Enfermedad.

  Tracks `:provided_fields` when built via `from_params/1` so omitted fields
  stay untouched while explicitly supplied values (including `nil` and `false`)
  are passed to domain validation.
  """

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadDTO

  @fields [
    :nombre,
    :nombre_cientifico,
    :nivel_gravedad,
    :sintomas,
    :medicamentos,
    :es_contagiosa,
    :es_cubierta_por_pos,
    :requiere_incapacidad
  ]

  @type t :: %__MODULE__{
          nombre: String.t() | nil,
          nombre_cientifico: String.t() | nil,
          nivel_gravedad: atom() | String.t() | nil,
          sintomas: String.t() | [String.t()] | nil,
          medicamentos: String.t() | [String.t()] | nil,
          es_contagiosa: boolean() | nil,
          es_cubierta_por_pos: boolean() | nil,
          requiere_incapacidad: boolean() | nil,
          provided_fields: [atom()] | nil
        }

  defstruct @fields ++ [provided_fields: nil]

  @doc """
  Builds an `UpdateEnfermedadDTO` from an atom-keyed or string-keyed parameter map.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {present, attrs} = EnfermedadDTO.extract_params(params, @fields)
    struct(__MODULE__, Map.put(attrs, :provided_fields, present))
  end

  def from_params(_params), do: %__MODULE__{provided_fields: []}

  @doc """
  Converts the DTO into a map of attributes suitable for `Enfermedad.update/2`.
  """
  @spec to_domain_attrs(t()) :: map()
  def to_domain_attrs(%__MODULE__{provided_fields: fields} = dto) when is_list(fields) do
    Map.new(fields, fn field -> {field, Map.get(dto, field)} end)
  end

  def to_domain_attrs(%__MODULE__{} = dto) do
    Enum.reduce(@fields, %{}, fn field, acc ->
      case Map.get(dto, field) do
        nil -> acc
        value -> Map.put(acc, field, value)
      end
    end)
  end
end
