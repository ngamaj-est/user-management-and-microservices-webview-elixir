defmodule EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad do
  @moduledoc """
  Domain entity representing an Enfermedad (Disease) aggregate in the system.

  Enforces invariants from value objects (`NombreEnfermedad`, `NombreCientifico`,
  `Sintomas`, `Medicamentos`), `NivelGravedadEnum`, and boolean clinical flags.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum
  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.InvalidEnfermedadDataException

  alias EnfermedadesApp.Domain.Enfermedades.ValueObjects.{
    Medicamentos,
    NombreCientifico,
    NombreEnfermedad,
    Sintomas,
    ValueObjectHelper
  }

  @type t :: %__MODULE__{
          id: integer() | String.t() | nil,
          nombre: String.t(),
          nombre_cientifico: String.t(),
          nivel_gravedad: NivelGravedadEnum.t(),
          sintomas: String.t(),
          medicamentos: String.t(),
          es_contagiosa: boolean(),
          es_cubierta_por_pos: boolean(),
          requiere_incapacidad: boolean(),
          created_at: DateTime.t() | NaiveDateTime.t() | nil,
          updated_at: DateTime.t() | NaiveDateTime.t() | nil
        }

  @enforce_keys [
    :nombre,
    :nombre_cientifico,
    :nivel_gravedad,
    :sintomas,
    :medicamentos,
    :es_contagiosa,
    :es_cubierta_por_pos,
    :requiere_incapacidad
  ]

  defstruct [
    :id,
    :nombre,
    :nombre_cientifico,
    :nivel_gravedad,
    :sintomas,
    :medicamentos,
    :es_contagiosa,
    :es_cubierta_por_pos,
    :requiere_incapacidad,
    :created_at,
    :updated_at
  ]

  @doc """
  Creates a new validated `Enfermedad` entity from raw attributes.

  Defaults boolean flags (`:es_contagiosa`, `:es_cubierta_por_pos`,
  `:requiere_incapacidad`) to `false` when omitted or `nil`.
  """
  @spec create(map()) :: {:ok, t()} | {:error, %InvalidEnfermedadDataException{}}
  def create(attrs) when is_map(attrs) do
    with {:ok, %NombreEnfermedad{value: nombre}} <-
           NombreEnfermedad.new(Map.get(attrs, :nombre)),
         {:ok, %NombreCientifico{value: nombre_cientifico}} <-
           NombreCientifico.new(Map.get(attrs, :nombre_cientifico)),
         {:ok, nivel_gravedad} <- NivelGravedadEnum.parse(Map.get(attrs, :nivel_gravedad)),
         {:ok, %Sintomas{value: sintomas}} <- Sintomas.new(Map.get(attrs, :sintomas)),
         {:ok, %Medicamentos{value: medicamentos}} <-
           Medicamentos.new(Map.get(attrs, :medicamentos)),
         {:ok, es_contagiosa} <-
           parse_create_boolean(attrs, :es_contagiosa, :invalid_es_contagiosa),
         {:ok, es_cubierta_por_pos} <-
           parse_create_boolean(attrs, :es_cubierta_por_pos, :invalid_es_cubierta_por_pos),
         {:ok, requiere_incapacidad} <-
           parse_create_boolean(attrs, :requiere_incapacidad, :invalid_requiere_incapacidad) do
      {:ok,
       %__MODULE__{
         id: Map.get(attrs, :id),
         nombre: nombre,
         nombre_cientifico: nombre_cientifico,
         nivel_gravedad: nivel_gravedad,
         sintomas: sintomas,
         medicamentos: medicamentos,
         es_contagiosa: es_contagiosa,
         es_cubierta_por_pos: es_cubierta_por_pos,
         requiere_incapacidad: requiere_incapacidad,
         created_at: Map.get(attrs, :created_at),
         updated_at: Map.get(attrs, :updated_at)
       }}
    else
      {:error, reason} -> {:error, InvalidEnfermedadDataException.from_reason(reason)}
    end
  end

  def create(_attrs) do
    {:error,
     InvalidEnfermedadDataException.exception(message: "Enfermedad attributes must be a map")}
  end

  @doc """
  Updates an existing `Enfermedad` entity with the supplied partial attributes.

  Only fields present in `attrs` are validated and updated; omitted fields
  preserve their existing values without re-running validation.
  """
  @spec update(t(), map()) :: {:ok, t()} | {:error, %InvalidEnfermedadDataException{}}
  def update(%__MODULE__{} = enfermedad, attrs) when is_map(attrs) do
    with {:ok, nombre} <-
           maybe_update(attrs, :nombre, enfermedad.nombre, &unwrap_vo(&1, NombreEnfermedad)),
         {:ok, nombre_cientifico} <-
           maybe_update(
             attrs,
             :nombre_cientifico,
             enfermedad.nombre_cientifico,
             &unwrap_vo(&1, NombreCientifico)
           ),
         {:ok, nivel_gravedad} <-
           maybe_update(
             attrs,
             :nivel_gravedad,
             enfermedad.nivel_gravedad,
             &NivelGravedadEnum.parse/1
           ),
         {:ok, sintomas} <-
           maybe_update(attrs, :sintomas, enfermedad.sintomas, &unwrap_vo(&1, Sintomas)),
         {:ok, medicamentos} <-
           maybe_update(
             attrs,
             :medicamentos,
             enfermedad.medicamentos,
             &unwrap_vo(&1, Medicamentos)
           ),
         {:ok, es_contagiosa} <-
           maybe_update(
             attrs,
             :es_contagiosa,
             enfermedad.es_contagiosa,
             &validate_boolean(&1, :invalid_es_contagiosa)
           ),
         {:ok, es_cubierta_por_pos} <-
           maybe_update(
             attrs,
             :es_cubierta_por_pos,
             enfermedad.es_cubierta_por_pos,
             &validate_boolean(&1, :invalid_es_cubierta_por_pos)
           ),
         {:ok, requiere_incapacidad} <-
           maybe_update(
             attrs,
             :requiere_incapacidad,
             enfermedad.requiere_incapacidad,
             &validate_boolean(&1, :invalid_requiere_incapacidad)
           ) do
      {:ok,
       %{
         enfermedad
         | nombre: nombre,
           nombre_cientifico: nombre_cientifico,
           nivel_gravedad: nivel_gravedad,
           sintomas: sintomas,
           medicamentos: medicamentos,
           es_contagiosa: es_contagiosa,
           es_cubierta_por_pos: es_cubierta_por_pos,
           requiere_incapacidad: requiere_incapacidad,
           updated_at: Map.get(attrs, :updated_at, enfermedad.updated_at)
       }}
    else
      {:error, reason} -> {:error, InvalidEnfermedadDataException.from_reason(reason)}
    end
  end

  def update(%__MODULE__{}, _attrs) do
    {:error, InvalidEnfermedadDataException.exception(message: "Update attributes must be a map")}
  end

  @doc """
  Returns `true` if the enfermedad is contagious.
  """
  @spec contagiosa?(t()) :: boolean()
  def contagiosa?(%__MODULE__{es_contagiosa: value}), do: value

  @doc """
  Returns `true` if the enfermedad is covered by POS.
  """
  @spec cubierta_por_pos?(t()) :: boolean()
  def cubierta_por_pos?(%__MODULE__{es_cubierta_por_pos: value}), do: value

  @doc """
  Returns `true` if the enfermedad requires medical leave/disability.
  """
  @spec requiere_incapacidad?(t()) :: boolean()
  def requiere_incapacidad?(%__MODULE__{requiere_incapacidad: value}), do: value

  @doc """
  Returns `true` if severity is `:grave` or `:critica`.
  """
  @spec grave_o_critica?(t()) :: boolean()
  def grave_o_critica?(%__MODULE__{nivel_gravedad: level}) do
    level in [NivelGravedadEnum.grave(), NivelGravedadEnum.critica()]
  end

  @doc """
  Returns the normalized list of symptoms.
  """
  @spec sintomas_list(t()) :: [String.t()]
  def sintomas_list(%__MODULE__{sintomas: sintomas}), do: ValueObjectHelper.split_items(sintomas)

  @doc """
  Returns the normalized list of medications.
  """
  @spec medicamentos_list(t()) :: [String.t()]
  def medicamentos_list(%__MODULE__{medicamentos: medicamentos}) do
    ValueObjectHelper.split_items(medicamentos)
  end

  defp maybe_update(attrs, key, current, validator) do
    case Map.fetch(attrs, key) do
      {:ok, value} -> validator.(value)
      :error -> {:ok, current}
    end
  end

  defp unwrap_vo(raw, vo_module) do
    with {:ok, %{value: value}} <- vo_module.new(raw), do: {:ok, value}
  end

  defp parse_create_boolean(attrs, key, error_reason) do
    case Map.fetch(attrs, key) do
      {:ok, nil} -> {:ok, false}
      {:ok, value} -> validate_boolean(value, error_reason)
      :error -> {:ok, false}
    end
  end

  defp validate_boolean(value, _error_reason) when is_boolean(value), do: {:ok, value}
  defp validate_boolean(_value, error_reason), do: {:error, error_reason}
end
