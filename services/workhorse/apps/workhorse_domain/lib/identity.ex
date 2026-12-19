defmodule WorkhorseDomain.Identity do
  @moduledoc """
  The WorkhorseDomain.Identity context.
  """

  alias WorkhorseDomain.Identity.Scope
  alias WorkhorseDomain.Identity.Roles
  alias WorkhorseDomain.Identity.Permissions

  def build_scope(claims) when is_map(claims) do
    with {:ok, roles} <- Roles.to_atoms(claims["roles"]),
         {:ok, permissions} <- Permissions.to_list(claims["scope"]) do
      scope = %Scope{
        user_id: claims["sub"],
        username: nil,
        roles: roles,
        permissions: permissions
      }

      {:ok, scope}
    end
  end
end
