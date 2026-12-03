defmodule EnfermedadesAppWeb.PageController do
  use EnfermedadesAppWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
