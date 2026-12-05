defmodule EnfermedadesApp.Application.Users.DTOs.ListUsersQueryDTO do
  @moduledoc """
  Input query DTO carrying filter and pagination options for listing Users.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserDTO

  @default_page 1
  @default_per_page 20
  @max_per_page 100
  @fields [:status, :role, :role_id, :search, :page, :per_page]

  @type t :: %__MODULE__{
          status: atom() | String.t() | nil,
          role: atom() | integer() | String.t() | nil,
          role_id: integer() | String.t() | nil,
          search: String.t() | nil,
          page: pos_integer(),
          per_page: pos_integer()
        }

  defstruct status: nil,
            role: nil,
            role_id: nil,
            search: nil,
            page: @default_page,
            per_page: @default_per_page

  @doc """
  Builds a normalized `ListUsersQueryDTO` from query parameters.
  """
  @spec from_params(map() | term()) :: t()
  def from_params(params) when is_map(params) do
    {_present, attrs} = UserDTO.extract_params(params, @fields)

    %__MODULE__{
      status: normalize_blank(Map.get(attrs, :status)),
      role: normalize_blank(Map.get(attrs, :role)),
      role_id: parse_optional_role_id(Map.get(attrs, :role_id)),
      search: normalize_blank(Map.get(attrs, :search)),
      page: UserDTO.parse_bounded_pos_integer(Map.get(attrs, :page), @default_page, 1, 10_000),
      per_page:
        UserDTO.parse_bounded_pos_integer(
          Map.get(attrs, :per_page),
          @default_per_page,
          1,
          @max_per_page
        )
    }
  end

  def from_params(_params), do: %__MODULE__{}

  @doc """
  Converts the query DTO into a filter map for `UserRepositoryPort.list/1`,
  including computed `:limit` and `:offset`.
  """
  @spec to_filters(t()) :: map()
  def to_filters(%__MODULE__{} = dto) do
    %{
      status: dto.status,
      role: dto.role,
      role_id: dto.role_id,
      search: dto.search,
      page: dto.page,
      per_page: dto.per_page,
      limit: dto.per_page,
      offset: (dto.page - 1) * dto.per_page
    }
    |> Enum.reject(fn {_k, v} -> is_nil(v) end)
    |> Map.new()
  end

  defp normalize_blank(value) when is_binary(value) do
    case String.trim(value) do
      "" -> nil
      trimmed -> trimmed
    end
  end

  defp normalize_blank(value), do: value

  defp parse_optional_role_id(nil), do: nil
  defp parse_optional_role_id(""), do: nil
  defp parse_optional_role_id(role_id), do: UserDTO.parse_integer(role_id, role_id)
end
