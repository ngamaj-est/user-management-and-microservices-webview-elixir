defmodule EnfermedadesApp.Infrastructure.Security.UserSecurityTest do
  use ExUnit.Case, async: false

  import Phoenix.ConnTest
  import Plug.Conn

  alias EnfermedadesApp.Domain.Users.Exceptions.UserNotFoundException
  alias EnfermedadesApp.Domain.Users.Models.User

  alias EnfermedadesApp.Infrastructure.Security.{
    AuthErrorHandler,
    AuthPipeline,
    BcryptPasswordHasher,
    Guardian,
    GuardianTokenProvider
  }

  alias EnfermedadesApp.Infrastructure.Security.Plugs.{
    EnsureActiveUserPlug,
    RequireRolePlug
  }

  defmodule StubUserRepo do
    def get_by_id("1") do
      User.create(%{
        id: 1,
        name: "Admin User",
        email: "admin@crud.com",
        password_hash: "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890",
        role: :admin,
        status: :active
      })
    end

    def get_by_id("2") do
      User.create(%{
        id: 2,
        name: "Inactive User",
        email: "inactive@crud.com",
        password_hash: "$2b$12$eImiTXuWVxfM37uY4JANjQ1234567890",
        role: :user,
        status: :inactive
      })
    end

    def get_by_id(id), do: {:error, UserNotFoundException.exception(id: id)}
  end

  setup do
    previous_repo = Application.get_env(:enfermedades_app, :user_repository_adapter)
    Application.put_env(:enfermedades_app, :user_repository_adapter, StubUserRepo)

    # Ensure Guardian secret_key is present even when running with --no-start
    previous_guardian_cfg = Application.get_env(:enfermedades_app, Guardian, [])

    unless Keyword.has_key?(previous_guardian_cfg, :secret_key) do
      Application.put_env(
        :enfermedades_app,
        Guardian,
        Keyword.put(
          previous_guardian_cfg,
          :secret_key,
          "test_secret_key_for_guardian_must_be_long_enough_2026_1234567890"
        )
      )
    end

    on_exit(fn ->
      if previous_repo do
        Application.put_env(:enfermedades_app, :user_repository_adapter, previous_repo)
      else
        Application.delete_env(:enfermedades_app, :user_repository_adapter)
      end

      Application.put_env(:enfermedades_app, Guardian, previous_guardian_cfg)
    end)

    {:ok, admin} = StubUserRepo.get_by_id("1")
    {:ok, inactive_user} = StubUserRepo.get_by_id("2")
    {:ok, admin: admin, inactive_user: inactive_user}
  end

  describe "BcryptPasswordHasher" do
    test "hashes and verifies passwords safely" do
      hash = BcryptPasswordHasher.hash_password("Secret123*")
      assert is_binary(hash)
      assert byte_size(hash) >= 50
      assert BcryptPasswordHasher.verify_password("Secret123*", hash)
      refute BcryptPasswordHasher.verify_password("WrongPass", hash)
      refute BcryptPasswordHasher.verify_password(nil, hash)
    end
  end

  describe "Guardian & GuardianTokenProvider" do
    test "generates and verifies JWT tokens with user claims", %{admin: admin} do
      assert {:ok, token} = GuardianTokenProvider.generate_token(admin)
      assert is_binary(token)

      assert {:ok, claims} = GuardianTokenProvider.verify_token(token)
      assert claims["sub"] == "1"
      assert claims["role"] == "admin"
      assert claims["email"] == "admin@crud.com"

      assert {:ok, loaded_user} = Guardian.resource_from_claims(claims)
      assert loaded_user.id == 1
      assert loaded_user.email == "admin@crud.com"

      assert {:error, _} = GuardianTokenProvider.verify_token("invalid.jwt.token")
      assert {:error, :invalid_token} = GuardianTokenProvider.verify_token("")
      assert {:error, :invalid_subject} = Guardian.subject_for_token(%{id: nil}, %{})
    end
  end

  describe "AuthPipeline & AuthErrorHandler" do
    test "rejects missing or invalid Bearer tokens with 401 JSON" do
      unauth_conn =
        build_conn()
        |> AuthPipeline.call(AuthPipeline.init([]))

      assert unauth_conn.halted
      assert unauth_conn.status == 401
      assert Jason.decode!(unauth_conn.resp_body)["error"]["code"] == "unauthenticated"

      invalid_conn =
        build_conn()
        |> put_req_header("authorization", "Bearer bad.token.here")
        |> AuthPipeline.call(AuthPipeline.init([]))

      assert invalid_conn.halted
      assert invalid_conn.status == 401
      assert Jason.decode!(invalid_conn.resp_body)["error"]["code"] == "invalid_token"
    end

    test "authenticates valid Bearer tokens and loads the User resource", %{admin: admin} do
      {:ok, token} = GuardianTokenProvider.generate_token(admin)

      authed_conn =
        build_conn()
        |> put_req_header("authorization", "Bearer #{token}")
        |> AuthPipeline.call(AuthPipeline.init([]))

      refute authed_conn.halted
      assert Guardian.Plug.current_resource(authed_conn).id == 1
    end

    test "formats unauthorized guardian errors as 403 JSON" do
      conn = AuthErrorHandler.auth_error(build_conn(), {:unauthorized, :forbidden}, [])
      assert conn.halted
      assert conn.status == 403
      assert Jason.decode!(conn.resp_body)["error"]["code"] == "unauthorized_user_action"
    end
  end

  describe "EnsureActiveUserPlug & RequireRolePlug" do
    test "allows active admin and rejects inactive or unauthorized users", %{
      admin: admin,
      inactive_user: inactive_user
    } do
      {:ok, admin_token} = GuardianTokenProvider.generate_token(admin)
      {:ok, inactive_token} = GuardianTokenProvider.generate_token(inactive_user)

      admin_conn =
        build_conn()
        |> put_req_header("authorization", "Bearer #{admin_token}")
        |> AuthPipeline.call(AuthPipeline.init([]))
        |> EnsureActiveUserPlug.call(EnsureActiveUserPlug.init([]))
        |> RequireRolePlug.call(RequireRolePlug.init(roles: [:admin], action: :delete_user))

      refute admin_conn.halted

      inactive_conn =
        build_conn()
        |> put_req_header("authorization", "Bearer #{inactive_token}")
        |> AuthPipeline.call(AuthPipeline.init([]))
        |> EnsureActiveUserPlug.call(EnsureActiveUserPlug.init([]))

      assert inactive_conn.halted
      assert inactive_conn.status == 403
      assert Jason.decode!(inactive_conn.resp_body)["error"]["code"] == "user_inactive"

      forbidden_conn =
        build_conn()
        |> put_req_header("authorization", "Bearer #{inactive_token}")
        |> AuthPipeline.call(AuthPipeline.init([]))
        |> RequireRolePlug.call(RequireRolePlug.init(roles: [:admin], action: :delete_user))

      assert forbidden_conn.halted
      assert forbidden_conn.status == 403

      assert Jason.decode!(forbidden_conn.resp_body)["error"]["code"] ==
               "unauthorized_user_action"
    end
  end
end
