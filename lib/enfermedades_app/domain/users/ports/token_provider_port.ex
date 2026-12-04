defmodule EnfermedadesApp.Domain.Users.Ports.TokenProviderPort do
  @moduledoc """
  Outbound port for generating and verifying authentication tokens for users.

  Decouples domain and application layers from concrete token libraries (such as Guardian).
  """

  alias EnfermedadesApp.Domain.Users.Models.User

  @doc """
  Generates a signed authentication token for the given user.
  """
  @callback generate_token(%User{}) :: {:ok, String.t()} | {:error, term()}

  @doc """
  Verifies a token and returns its decoded claims.
  """
  @callback verify_token(token :: String.t()) :: {:ok, map()} | {:error, term()}
end
