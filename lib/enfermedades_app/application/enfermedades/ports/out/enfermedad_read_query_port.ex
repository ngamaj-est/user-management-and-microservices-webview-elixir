defmodule EnfermedadesApp.Application.Enfermedades.Ports.Out.EnfermedadReadQueryPort do
  @moduledoc """
  Outbound application read-query port for paginated Enfermedad listing and counting.

  Complements `EnfermedadRepositoryPort` for CRUDL list queries that require total
  record counts alongside filtered/paginated results.
  """

  alias EnfermedadesApp.Domain.Enfermedades.Models.Enfermedad

  @type query_input :: struct() | map()
  @type paginated_result :: %{items: [Enfermedad.t()], total: non_neg_integer()}

  @doc """
  Returns paginated Enfermedad entities matching `query` along with the total count.
  """
  @callback list_paginated(query_input()) :: {:ok, paginated_result()} | {:error, term()}

  @doc """
  Returns the total number of Enfermedades matching the given filter criteria.
  """
  @callback count(map() | keyword()) :: {:ok, non_neg_integer()} | {:error, term()}
end
