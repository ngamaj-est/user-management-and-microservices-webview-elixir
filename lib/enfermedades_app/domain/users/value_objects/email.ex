defmodule EnfermedadesApp.Domain.Users.ValueObjects.Email do
  @enforce_keys [:value]
  defstruct [:value]

  @email_regex ~r/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/

  def new(raw) when is_binary(raw) do
    normalized = raw |> String.trim() |> String.downcase()

    if Regex.match?(@email_regex, normalized),
      do: {:ok, %__MODULE__{value: normalized}},
      else: {:error, :invalid_user_email}
  end

  def new(_), do: {:error, :invalid_user_email}
end
