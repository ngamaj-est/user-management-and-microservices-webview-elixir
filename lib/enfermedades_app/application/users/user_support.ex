defmodule EnfermedadesApp.Application.Users.UserSupport do
  @moduledoc """
  Shared helper functions for User application commands and queries.

  Handles outbound adapter resolution (with runtime option overrides for testing
  and `Application.get_env/2` defaults), email/password input validation, and
  optional event publishing / notification dispatch.
  """

  alias EnfermedadesApp.Application.Users.DTOs.UserResponseDTO
  alias EnfermedadesApp.Domain.Users.Exceptions.InvalidUserDataException
  alias EnfermedadesApp.Domain.Users.Models.User
  alias EnfermedadesApp.Domain.Users.ValueObjects.{Email, Password}

  @max_email_length 150

  @doc """
  Resolves a required outbound adapter module from `opts` or application config.
  """
  @spec resolve_adapter!(keyword(), atom(), atom()) :: module()
  def resolve_adapter!(opts, opt_key, config_key)
      when is_list(opts) and is_atom(opt_key) and is_atom(config_key) do
    case resolve_optional_adapter(opts, opt_key, config_key) do
      nil ->
        raise ArgumentError,
              "Missing adapter for #{inspect(opt_key)} / #{inspect(config_key)}"

      adapter ->
        adapter
    end
  end

  @doc """
  Resolves an optional outbound adapter module from `opts` or application config.
  """
  @spec resolve_optional_adapter(keyword(), atom(), atom()) :: module() | nil
  def resolve_optional_adapter(opts, opt_key, config_key)
      when is_list(opts) and is_atom(opt_key) and is_atom(config_key) do
    with :error <- Keyword.fetch(opts, opt_key),
         :error <- Keyword.fetch(opts, config_key) do
      Application.get_env(:enfermedades_app, config_key)
    else
      {:ok, adapter} -> adapter
    end
  end

  @doc """
  Validates and normalizes an email string into `{:ok, normalized_email}` or `{:error, %InvalidUserDataException{}}`.
  """
  @spec validate_email(term()) :: {:ok, String.t()} | {:error, %InvalidUserDataException{}}
  def validate_email(raw_email) do
    with {:ok, %Email{value: normalized}} <- Email.new(raw_email),
         true <- String.length(normalized) <= @max_email_length do
      {:ok, normalized}
    else
      _ -> {:error, InvalidUserDataException.from_reason(:invalid_user_email)}
    end
  end

  @doc """
  Validates a raw password string against domain rules.
  """
  @spec validate_raw_password(term()) :: :ok | {:error, %InvalidUserDataException{}}
  def validate_raw_password(raw_password) do
    case Password.validate_raw(raw_password) do
      :ok -> :ok
      {:error, reason} -> {:error, InvalidUserDataException.from_reason(reason)}
    end
  end

  @doc """
  Publishes a domain event if an event publisher adapter is configured or supplied.
  """
  @spec publish_event(struct(), keyword()) :: :ok | {:error, term()}
  def publish_event(event, opts) when is_struct(event) and is_list(opts) do
    case resolve_optional_adapter(opts, :event_publisher, :user_event_publisher_adapter) do
      nil -> :ok
      publisher -> publisher.publish(event)
    end
  end

  @doc """
  Dispatches a user notification if a notification adapter is configured or supplied.
  """
  @spec notify(atom(), User.t() | UserResponseDTO.t(), keyword()) :: :ok | {:error, term()}
  def notify(callback, recipient, opts) when is_atom(callback) and is_list(opts) do
    case resolve_optional_adapter(opts, :notifier, :user_notification_adapter) do
      nil -> :ok
      notifier -> apply(notifier, callback, [recipient])
    end
  end

  @doc """
  Executes an idempotent user status transition, persists it, and emits event/notification.
  """
  @spec change_status(
          integer() | String.t(),
          atom(),
          (User.t() -> User.t()),
          (User.t() -> struct()),
          keyword()
        ) :: {:ok, UserResponseDTO.t()} | {:error, term()}
  def change_status(user_id, target_status, transition_fn, event_fn, opts)
      when is_atom(target_status) and is_function(transition_fn, 1) and
             is_function(event_fn, 1) and is_list(opts) do
    user_repo = resolve_adapter!(opts, :user_repository, :user_repository_adapter)

    with {:ok, user} <- user_repo.get_by_id(user_id) do
      if user.status == target_status do
        {:ok, UserResponseDTO.from_domain(user)}
      else
        updated = transition_fn.(user)

        with {:ok, saved} <- user_repo.update(updated),
             :ok <- publish_event(event_fn.(saved), opts) do
          response = UserResponseDTO.from_domain(saved)
          _ = notify(:notify_status_changed, response, opts)
          {:ok, response}
        end
      end
    end
  end
end
