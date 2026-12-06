defmodule WorkhorseServiceDomain.Identity do
  @moduledoc """
  The Identity context.
  """

  alias WorkhorseServiceDomain.Identity.Scope
  alias WorkhorseServiceDomain.Identity.Roles

  def build_scope(claims) do
    # TODO: check login.json file
    # roles = Map.get(claims, "roles", [])

    permissions =
      claims
      |> Map.get("scope", "")
      |> String.split(" ", trim: true)

    %Scope{
      user_id: claims["sub"],
      # username: claims["sub"],
      # roles: List.first(roles),
      roles: [Roles.admin()],
      permissions: permissions
    }
  end
end
