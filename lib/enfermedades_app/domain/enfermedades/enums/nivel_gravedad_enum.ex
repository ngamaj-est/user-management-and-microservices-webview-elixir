defmodule EnfermedadesApp.Domain.Enfermedades.Enums.NivelGravedadEnum do
  @moduledoc """
  Domain enum representing the severity level (`nivel_gravedad`) of an Enfermedad.

  Matches the database constraint `('Leve', 'Moderada', 'Grave', 'Critica')`.
  """

  @type t :: :leve | :moderada | :grave | :critica

  @leve :leve
  @moderada :moderada
  @grave :grave
  @critica :critica

  @spec leve() :: t()
  def leve, do: @leve

  @spec moderada() :: t()
  def moderada, do: @moderada

  @spec grave() :: t()
  def grave, do: @grave

  @spec critica() :: t()
  def critica, do: @critica

  @spec values() :: [t()]
  def values, do: [@leve, @moderada, @grave, @critica]

  @spec labels() :: [String.t()]
  def labels, do: Enum.map(values(), &label/1)

  @spec parse(term()) :: {:ok, t()} | {:error, :invalid_nivel_gravedad}
  def parse(level) when level in [@leve, @moderada, @grave, @critica], do: {:ok, level}

  def parse(level) when is_binary(level) do
    case String.downcase(String.trim(level)) do
      "leve" -> {:ok, @leve}
      "moderada" -> {:ok, @moderada}
      "grave" -> {:ok, @grave}
      "critica" -> {:ok, @critica}
      "crítica" -> {:ok, @critica}
      _ -> {:error, :invalid_nivel_gravedad}
    end
  end

  def parse(_), do: {:error, :invalid_nivel_gravedad}

  @spec label(t()) :: String.t()
  def label(@leve), do: "Leve"
  def label(@moderada), do: "Moderada"
  def label(@grave), do: "Grave"
  def label(@critica), do: "Critica"
end
