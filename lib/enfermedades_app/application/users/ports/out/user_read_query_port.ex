defmodule EnfermedadesApp.Application.Users.Ports.Out.UserReadQueryPort do
  @moduledoc """
  Outbound application read-query port for paginated User listing and counting.

  Complements `UserRepositoryPort` for CRUDL list queries that require total
  record counts alongside filtered/paginated results.
  """

  alias EnfermedadesApp.Application.Users.DTOs.ListUsersQueryDTO
  alias EnfermedadesApp.Domain.Users.Models.User

  @type paginated_result :: %{items: [User.t()], total: non_neg_integer()}

  @doc """
  Returns paginated User entities matching `query` along with the total count.
  """
  @callback list_paginated(ListUsersQueryDTO.t()) :: {:ok, paginated_result()} | {:error, term()}

  @doc """
  Returns the total number of Users matching the given filter criteria.
  """
  @callback count(map() | keyword()) :: {:ok, non_neg_integer()} | {:error, term()}
end
