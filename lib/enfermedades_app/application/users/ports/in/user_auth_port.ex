defmodule EnfermedadesApp.Application.Users.Ports.In.UserAuthPort do
  @moduledoc """
  Inbound (driving) application port for User authentication use cases.
  """

  alias EnfermedadesApp.Application.Users.DTOs.{AuthUserResponseDTO, LoginUserDTO}

  @doc """
  Authenticates a User and issues an authentication response with token.
  """
  @callback login(LoginUserDTO.t() | map(), keyword()) ::
              {:ok, AuthUserResponseDTO.t()} | {:error, term()}
end
