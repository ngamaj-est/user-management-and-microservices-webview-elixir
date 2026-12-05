defmodule EnfermedadesApp.Application.Users.Services.UserApplicationService do
  @moduledoc """
  Application service facade for the User module.

  Implements the inbound ports (`UserCommandPort`, `UserQueryPort`, and
  `UserAuthPort`) and delegates execution to CQRS command and query handlers.
  """

  @behaviour EnfermedadesApp.Application.Users.Ports.In.UserCommandPort
  @behaviour EnfermedadesApp.Application.Users.Ports.In.UserQueryPort
  @behaviour EnfermedadesApp.Application.Users.Ports.In.UserAuthPort

  alias EnfermedadesApp.Application.Users.Commands.{
    ActivateUserCommand,
    ChangeUserPasswordCommand,
    CreateUserCommand,
    DeactivateUserCommand,
    DeleteUserCommand,
    LoginUserCommand,
    UpdateUserCommand
  }

  alias EnfermedadesApp.Application.Users.DTOs.ListUsersQueryDTO

  alias EnfermedadesApp.Application.Users.Queries.{
    GetUserByEmailQuery,
    GetUserByIdQuery,
    ListUsersQuery
  }

  @impl EnfermedadesApp.Application.Users.Ports.In.UserCommandPort
  def create_user(dto_or_params, opts \\ []) do
    CreateUserCommand.execute(dto_or_params, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserCommandPort
  def update_user(user_id, dto_or_params, opts \\ []) do
    UpdateUserCommand.execute(user_id, dto_or_params, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserCommandPort
  def delete_user(user_id, opts \\ []) do
    DeleteUserCommand.execute(user_id, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserCommandPort
  def activate_user(user_id, opts \\ []) do
    ActivateUserCommand.execute(user_id, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserCommandPort
  def deactivate_user(user_id, opts \\ []) do
    DeactivateUserCommand.execute(user_id, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserCommandPort
  def change_password(user_id, dto_or_params, opts \\ []) do
    ChangeUserPasswordCommand.execute(user_id, dto_or_params, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserQueryPort
  def get_user_by_id(user_id, opts \\ []) do
    GetUserByIdQuery.execute(user_id, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserQueryPort
  def get_user_by_email(email, opts \\ []) do
    GetUserByEmailQuery.execute(email, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserQueryPort
  def list_users(dto_or_params \\ %ListUsersQueryDTO{}, opts \\ []) do
    ListUsersQuery.execute(dto_or_params, opts)
  end

  @impl EnfermedadesApp.Application.Users.Ports.In.UserAuthPort
  def login(dto_or_params, opts \\ []) do
    LoginUserCommand.execute(dto_or_params, opts)
  end
end
