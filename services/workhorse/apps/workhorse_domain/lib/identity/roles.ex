defmodule WorkhorseDomain.Identity.Roles do
  @moduledoc false

  @type t :: :admin | :manager | :user

  @roles [:admin, :manager, :user]

  @roles_as_strings Enum.map(@roles, &Atom.to_string/1)

  @error_message :invalid_roles

  for role <- @roles do
    def unquote(role)(), do: unquote(role)
  end

  @doc """
  Returns all valid roles.
  """
  def all, do: @roles

  @doc """
  Checks whether a role or list of roles is valid.
  """
  def valid?(role) when is_atom(role), do: role in @roles

  def valid?(roles) when is_list(roles) do
    roles != [] and Enum.all?(roles, &valid?/1)
  end

  def valid?(_), do: false

  @doc """
  Converts a list of strings into existing role atoms.

  Returns an error if any role is unknown.
  """
  @spec to_atoms([String.t()] | term()) :: {:ok, [t()]} | {:error, :invalid_roles}
  def to_atoms(roles) when is_list(roles) do
    if roles != [] and Enum.all?(roles, &(&1 in @roles_as_strings)) do
      {:ok, Enum.map(roles, &String.to_existing_atom/1)}
    else
      {:error, @error_message}
    end
  end

  def to_atoms(_), do: {:error, @error_message}
end
