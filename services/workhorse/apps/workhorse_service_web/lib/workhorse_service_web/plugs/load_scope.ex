defmodule WorkhorseServiceWeb.Plugs.LoadScope do
  import Plug.Conn

  alias WorkhorseServiceDomain.Identity

  def init(opts), do: opts

  def call(conn, _opts) do
    claims = conn.assigns.current_claims

    scope = Identity.build_scope(claims)

    assign(conn, :current_scope, scope)
  end
end
