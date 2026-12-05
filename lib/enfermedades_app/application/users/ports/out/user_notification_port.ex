defmodule EnfermedadesApp.Application.Users.Ports.Out.UserNotificationPort do
  @moduledoc """
  Outbound application port for delivering user-facing notifications.

  Decouples User use cases from concrete delivery mechanisms such as Swoosh
  mailers or external notification microservices.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Domain.Users.Models.User

  @type recipient :: User.t() | UserResponseDTO.t()

  @doc """
  Sends a welcome notification after a user account is created.
  """
  @callback notify_welcome(recipient()) :: :ok | {:error, term()}

  @doc """
  Sends a security notification when a user's password is changed.
  """
  @callback notify_password_changed(recipient()) :: :ok | {:error, term()}

  @doc """
  Sends a notification when a user's account status changes (activated/deactivated).
  """
  @callback notify_status_changed(recipient()) :: :ok | {:error, term()}
end
