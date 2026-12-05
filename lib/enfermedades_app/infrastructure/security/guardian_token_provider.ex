defmodule EnfermedadesApp.Infrastructure.Security.GuardianTokenProvider do
  @moduledoc """
  Guardian-backed implementation of `TokenProviderPort`.
  """

  @behaviour EnfermedadesApp.Domain.Users.Ports.TokenProviderPort

  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Infrastructure.Security.Guardian

  @impl true
  def generate_token(%User{} = user) do
    claims = %{
      "role" => Atom.to_string(user.role),
      "email" => user.email
    }

    case Guardian.encode_and_sign(user, claims) do
      {:ok, token, _full_claims} -> {:ok, token}
      {:error, _} = error -> error
    end
  end

  @impl true
  def verify_token(token) when is_binary(token) and token != "" do
    case Guardian.decode_and_verify(token) do
      {:ok, claims} -> {:ok, claims}
      {:error, _} = error -> error
    end
  end

  def verify_token(_token), do: {:error, :invalid_token}
end
