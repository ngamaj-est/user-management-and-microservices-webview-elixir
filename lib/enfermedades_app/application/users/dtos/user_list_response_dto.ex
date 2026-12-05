defmodule EnfermedadesApp.Application.Users.DTOs.UserListResponseDTO do
  @moduledoc """
  Output DTO representing a paginated list of Users for CRUDL list endpoints.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Domain.Users.Models.User

  @derive Jason.Encoder

  @type t :: %__MODULE__{
          items: [UserResponseDTO.t()],
          page: pos_integer(),
          per_page: pos_integer(),
          total: non_neg_integer()
        }

  defstruct items: [], page: 1, per_page: 20, total: 0

  @doc """
  Builds a `UserListResponseDTO` from a list of `%User{}` entities and optional metadata.
  """
  @spec from_domain([User.t()], keyword() | map()) :: t()
  def from_domain(users, meta \\ []) when is_list(users) and (is_list(meta) or is_map(meta)) do
    meta_map = if is_map(meta), do: meta, else: Map.new(meta)
    items = UserResponseDTO.from_domain_list(users)

    %__MODULE__{
      items: items,
      page: Map.get(meta_map, :page, 1),
      per_page: Map.get(meta_map, :per_page, 20),
      total: Map.get(meta_map, :total, length(items))
    }
  end

  @doc """
  Converts the list DTO and its nested items into plain maps.
  """
  @spec to_map(t()) :: map()
  def to_map(%__MODULE__{} = dto) do
    %{
      items: Enum.map(dto.items, &UserResponseDTO.to_map/1),
      page: dto.page,
      per_page: dto.per_page,
      total: dto.total
    }
  end
end
