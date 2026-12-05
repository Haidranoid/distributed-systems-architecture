defmodule WorkhorseServiceDomain.Identity do
  @moduledoc """
  The Identity context.
  """

  alias WorkhorseServiceDomain.Identity.Scope

  def build_scope(claims) do
    roles = Map.get(claims, "roles", [])

    permissions =
      claims
      |> Map.get("scope", "")
      |> String.split(" ", trim: true)

    %Scope{
      username: claims["sub"],
      role: List.first(roles),
      permissions: permissions
    }
  end
end
