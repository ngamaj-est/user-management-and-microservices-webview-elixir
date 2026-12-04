defmodule EnfermedadesApp.Domain.Users.Ports.UserRepositoryPort do
  @moduledoc """
  Outbound repository port for User persistence and CRUDL operations.
  """

  alias EnfermedadesApp.Domain.Users.Exceptions.{
    InvalidUserDataException,
    UserAlreadyExistsException,
    UserNotFoundException
  }

  alias EnfermedadesApp.Domain.Users.Models.User

  @type user_id :: integer() | String.t()
  @type list_filters :: map() | keyword()
  @type domain_error ::
          %UserNotFoundException{}
          | %UserAlreadyExistsException{}
          | %InvalidUserDataException{}
          | term()

  @doc """
  Persists a new user entity.
  """
  @callback create(%User{}) :: {:ok, %User{}} | {:error, domain_error()}

  @doc """
  Retrieves a user by its unique identifier.
  """
  @callback get_by_id(user_id()) :: {:ok, %User{}} | {:error, %UserNotFoundException{} | term()}

  @doc """
  Retrieves a user by its normalized email address.
  """
  @callback get_by_email(String.t()) ::
              {:ok, %User{}} | {:error, %UserNotFoundException{} | term()}

  @doc """
  Lists users matching the given optional filter criteria (e.g. status, role, search, pagination).
  """
  @callback list(list_filters()) :: {:ok, [%User{}]} | {:error, term()}

  @doc """
  Persists changes to an existing user entity.
  """
  @callback update(%User{}) :: {:ok, %User{}} | {:error, domain_error()}

  @doc """
  Deletes a user by its unique identifier.
  """
  @callback delete(user_id()) :: :ok | {:error, %UserNotFoundException{} | term()}

  @doc """
  Checks whether a user already exists with the given email address.
  """
  @callback exists_by_email?(String.t()) :: boolean()
end
