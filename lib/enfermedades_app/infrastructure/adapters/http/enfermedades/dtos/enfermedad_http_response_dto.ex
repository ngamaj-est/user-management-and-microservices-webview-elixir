defmodule EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.EnfermedadHttpResponseDTO do
  @moduledoc """
  HTTP/OpenAPI single-enfermedad response envelope (`%{data: EnfermedadHttpDTO}`).
  """

  require OpenApiSpex

  alias EnfermedadesApp.Application.Enfermedades.DTOs.EnfermedadResponseDTO
  alias EnfermedadesApp.Infrastructure.Adapters.Http.Enfermedades.DTOs.EnfermedadHttpDTO

  OpenApiSpex.schema(%{
    title: "EnfermedadResponse",
    description: "Standard JSON envelope for a single enfermedad resource.",
    type: :object,
    required: [:data],
    properties: %{
      data: EnfermedadHttpDTO
    }
  })

  @doc """
  Wraps an Application `EnfermedadResponseDTO` in an `EnfermedadHttpResponseDTO`.
  """
  @spec from_application(EnfermedadResponseDTO.t()) :: t()
  def from_application(%EnfermedadResponseDTO{} = dto) do
    %__MODULE__{data: EnfermedadHttpDTO.from_application(dto)}
  end
end
