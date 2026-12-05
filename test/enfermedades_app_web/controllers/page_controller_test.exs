defmodule EnfermedadesAppWeb.PageControllerTest do
  use EnfermedadesAppWeb.ConnCase

  test "GET / redirects unauthenticated visitors to /login", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert redirected_to(conn) == ~p"/login"
  end
end
