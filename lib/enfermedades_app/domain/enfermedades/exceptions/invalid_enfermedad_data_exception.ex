defmodule EnfermedadesApp.Domain.Enfermedades.Exceptions.InvalidEnfermedadDataException do
  @moduledoc """
  Domain exception representing enfermedad entity or value-object validation errors.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Exceptions.EnfermedadException

  @default_code :invalid_enfermedad_data
  @default_message "Invalid enfermedad data"
  @context_keys [:field, :value]

  @reason_specs %{
    invalid_enfermedad_nombre: %{
      field: :nombre,
      message: "Enfermedad nombre must be between 2 and 100 characters"
    },
    invalid_nombre_cientifico: %{
      field: :nombre_cientifico,
      message: "Nombre cientifico must be between 2 and 100 characters"
    },
    invalid_nivel_gravedad: %{
      field: :nivel_gravedad,
      message: "Nivel gravedad must be one of: Leve, Moderada, Grave, Critica"
    },
    invalid_sintomas: %{
      field: :sintomas,
      message: "Sintomas must be between 3 and 500 characters"
    },
    invalid_medicamentos: %{
      field: :medicamentos,
      message: "Medicamentos must be between 2 and 200 characters"
    },
    invalid_es_contagiosa: %{
      field: :es_contagiosa,
      message: "es_contagiosa flag must be a boolean"
    },
    invalid_es_cubierta_por_pos: %{
      field: :es_cubierta_por_pos,
      message: "es_cubierta_por_pos flag must be a boolean"
    },
    invalid_requiere_incapacidad: %{
      field: :requiere_incapacidad,
      message: "requiere_incapacidad flag must be a boolean"
    }
  }

  defexception message: @default_message, code: @default_code, details: %{}

  @impl true
  def exception(message) when is_binary(message) do
    %__MODULE__{message: message, code: @default_code, details: %{}}
  end

  def exception(reason) when is_atom(reason) do
    from_reason(reason)
  end

  def exception(opts) when is_list(opts) do
    {reason, opts} = Keyword.pop(opts, :reason)
    opts = apply_reason_defaults(opts, reason)

    EnfermedadException.build(__MODULE__, opts, @default_code, &build_message/1, @context_keys)
  end

  @doc """
  Builds an `InvalidEnfermedadDataException` from a domain validation reason atom.
  """
  @spec from_reason(atom(), keyword()) :: %__MODULE__{}
  def from_reason(reason, opts \\ []) when is_atom(reason) and is_list(opts) do
    exception([{:reason, reason} | opts])
  end

  defp apply_reason_defaults(opts, nil), do: opts

  defp apply_reason_defaults(opts, reason) when is_atom(reason) do
    spec = Map.get(@reason_specs, reason, %{})

    opts
    |> Keyword.put_new(:code, reason)
    |> maybe_put_field(Map.get(spec, :field))
    |> maybe_put_message(Map.get(spec, :message))
  end

  defp maybe_put_field(opts, nil), do: opts
  defp maybe_put_field(opts, field), do: Keyword.put_new(opts, :field, field)

  defp maybe_put_message(opts, nil), do: opts
  defp maybe_put_message(opts, message), do: Keyword.put_new(opts, :message, message)

  defp build_message(%{field: field}), do: "Invalid value for enfermedad field: #{field}"
  defp build_message(_details), do: @default_message
end
