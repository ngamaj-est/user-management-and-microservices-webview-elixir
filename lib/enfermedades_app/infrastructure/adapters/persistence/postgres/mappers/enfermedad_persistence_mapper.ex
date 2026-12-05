defmodule EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Mappers.EnfermedadPersistenceMapper do
  @moduledoc """
  Maps between `EnfermedadSchema` Ecto persistence records/changesets and
  `Enfermedad` domain entities/exceptions.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.{
    EnfermedadAlreadyExistsException,
    InvalidEnfermedadDataException
  }

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  alias EnfermedadesApp.Infrastructure.Adapters.Persistence.Postgres.Schemas.EnfermedadSchema

  @field_to_reason %{
    nombre: :invalid_enfermedad_nombre,
    nombre_cientifico: :invalid_nombre_cientifico,
    nivel_gravedad: :invalid_nivel_gravedad,
    sintomas: :invalid_sintomas,
    medicamentos: :invalid_medicamentos,
    es_contagiosa: :invalid_es_contagiosa,
    es_cubierta_por_pos: :invalid_es_cubierta_por_pos,
    requiere_incapacidad: :invalid_requiere_incapacidad
  }

  @doc """
  Converts an `EnfermedadSchema` record into an `Enfermedad` domain entity.
  """
  @spec to_domain(EnfermedadSchema.t()) :: Enfermedad.t()
  def to_domain(%EnfermedadSchema{} = schema) do
    %Enfermedad{
      id: schema.id,
      nombre: schema.nombre,
      nombre_cientifico: schema.nombre_cientifico,
      nivel_gravedad: resolve_nivel_gravedad(schema.nivel_gravedad),
      sintomas: schema.sintomas,
      medicamentos: schema.medicamentos,
      es_contagiosa: schema.es_contagiosa,
      es_cubierta_por_pos: schema.es_cubierta_por_pos,
      requiere_incapacidad: schema.requiere_incapacidad,
      created_at: schema.created_at,
      updated_at: schema.updated_at
    }
  end

  @doc """
  Converts an `Enfermedad` domain entity into persistence attributes for
  `EnfermedadSchema.changeset/2`.
  """
  @spec to_schema_attrs(Enfermedad.t()) :: map()
  def to_schema_attrs(%Enfermedad{} = enfermedad) do
    %{
      nombre: enfermedad.nombre,
      nombre_cientifico: enfermedad.nombre_cientifico,
      nivel_gravedad: NivelGravedadEnum.label(enfermedad.nivel_gravedad),
      sintomas: enfermedad.sintomas,
      medicamentos: enfermedad.medicamentos,
      es_contagiosa: enfermedad.es_contagiosa,
      es_cubierta_por_pos: enfermedad.es_cubierta_por_pos,
      requiere_incapacidad: enfermedad.requiere_incapacidad
    }
  end

  @doc """
  Translates an invalid `Ecto.Changeset` into an Enfermedad domain exception.
  """
  @spec changeset_error_to_domain(Ecto.Changeset.t()) ::
          %EnfermedadAlreadyExistsException{} | %InvalidEnfermedadDataException{}
  def changeset_error_to_domain(%Ecto.Changeset{errors: errors} = changeset) do
    if unique_nombre_error?(errors) do
      nombre = Ecto.Changeset.get_field(changeset, :nombre)
      EnfermedadAlreadyExistsException.exception(nombre: nombre)
    else
      case errors do
        [{field, _} | _] ->
          reason = Map.get(@field_to_reason, field, :invalid_enfermedad_data)
          InvalidEnfermedadDataException.from_reason(reason, field: field)

        _ ->
          InvalidEnfermedadDataException.exception([])
      end
    end
  end

  defp resolve_nivel_gravedad(raw_level) do
    case NivelGravedadEnum.parse(raw_level) do
      {:ok, level} -> level
      {:error, _} -> NivelGravedadEnum.leve()
    end
  end

  defp unique_nombre_error?(errors) do
    Enum.any?(errors, fn
      {:nombre, {_msg, opts}} -> Keyword.get(opts, :constraint) == :unique
      _ -> false
    end)
  end
end
