defmodule WorkhorseServiceWeb.Plugs.LoadScope do
  @moduledoc false
  import Plug.Conn

  alias WorkhorseDomain.Identity

  def init(opts), do: opts

  def call(conn, _opts) do
    claims = conn.assigns.current_claims

    scope = Identity.build_scope(claims)

    assign(conn, :current_scope, scope)
  end
end
