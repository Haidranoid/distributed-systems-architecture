defmodule WorkhorseServiceDomain.Identity.Roles do
  @roles [:admin, :manager, :user]
  @role_strings Enum.map(@roles, &Atom.to_string/1)

  @type t :: :admin | :manager | :user

  for role <- @roles do
    def unquote(role)(), do: unquote(role)
  end

  @doc """
  Returns all the valid roles
  """
  def all, do: @roles

  @doc """
  Functions to return the role as atom
  """

  # def admin, do: :admin
  # def manager, do: :manager
  # def user, do: :user

  def valid?(role) when is_atom(role), do: role in @roles

  def valid?(roles) when is_list(roles) do
    Enum.all?(roles, &(&1 in @roles))
  end

  @doc """
  Verifies if some of the roles is not a valid role
  declared in Roles
  """
  def from_strings(roles) when is_list(roles) do
    roles
    |> Enum.filter(&(&1 in @role_strings))
    |> Enum.map(&String.to_existing_atom/1)
  end
end
