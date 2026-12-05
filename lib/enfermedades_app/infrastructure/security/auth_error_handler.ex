defmodule EnfermedadesApp.Infrastructure.Security.AuthErrorHandler do
  @moduledoc """
  Guardian Plug error handler and shared JSON security response helper.
  """

  @behaviour Guardian.Plug.ErrorHandler

  import Plug.Conn

  alias EnfermedadesApp.Infrastructure.Adapters.Http.Users.DTOs.UserErrorHttpResponseDTO

  @impl Guardian.Plug.ErrorHandler
  def auth_error(conn, {type, reason}, _opts) do
    {status, code, message} = map_guardian_error(type)

    send_json_error(conn, status, %UserErrorHttpResponseDTO{
      error: %{
        code: code,
        message: message,
        details: %{reason: format_reason(reason)}
      }
    })
  end

  @doc """
  Renders a `UserErrorHttpResponseDTO` from a domain exception and halts the Plug pipeline.
  """
  @spec send_domain_error(Plug.Conn.t(), term()) :: Plug.Conn.t()
  def send_domain_error(conn, exception) do
    status = UserErrorHttpResponseDTO.http_status(exception)
    dto = UserErrorHttpResponseDTO.from_error(exception)
    send_json_error(conn, status, dto)
  end

  @doc """
  Sends a JSON error payload with the given HTTP status and halts the connection.
  """
  @spec send_json_error(Plug.Conn.t(), pos_integer(), UserErrorHttpResponseDTO.t()) ::
          Plug.Conn.t()
  def send_json_error(conn, status, %UserErrorHttpResponseDTO{} = dto) do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(status, Jason.encode!(dto))
    |> halt()
  end

  defp map_guardian_error(:unauthorized),
    do: {403, :unauthorized_user_action, "User is not authorized to access this resource"}

  defp map_guardian_error(:already_authenticated),
    do: {400, :already_authenticated, "Session is already authenticated"}

  defp map_guardian_error(:invalid_token),
    do: {401, :invalid_token, "Authentication token is invalid or expired"}

  defp map_guardian_error(:no_resource_found),
    do: {401, :unauthenticated, "Authenticated user resource could not be found"}

  defp map_guardian_error(_type),
    do: {401, :unauthenticated, "Authentication is required to access this resource"}

  defp format_reason(reason) when is_atom(reason) or is_binary(reason), do: reason
  defp format_reason(reason) when is_exception(reason), do: Exception.message(reason)
  defp format_reason(reason), do: inspect(reason)
end
