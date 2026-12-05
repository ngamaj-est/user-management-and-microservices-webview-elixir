defmodule EnfermedadesApp.Infrastructure.Security.Guardian do
  @moduledoc """
  Guardian JWT implementation for encoding and decoding User authentication tokens.
  """

  use Guardian, otp_app: :enfermedades_app

  alias EnfermedadesApp.Domain.Users.Models.User

  @impl true
  def subject_for_token(%User{id: id}, _claims) when not is_nil(id), do: {:ok, to_string(id)}
  def subject_for_token(%{id: id}, _claims) when not is_nil(id), do: {:ok, to_string(id)}
  def subject_for_token(_resource, _claims), do: {:error, :invalid_subject}

  @impl true
  def resource_from_claims(%{"sub" => id}) when is_binary(id) and id != "" do
    case Application.get_env(:enfermedades_app, :user_repository_adapter) do
      nil -> {:error, :missing_user_repository_adapter}
      repo -> repo.get_by_id(id)
    end
  end

  def resource_from_claims(_claims), do: {:error, :invalid_claims}
end
