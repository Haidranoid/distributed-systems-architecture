defmodule WorkhorseDomain.Identity.Permissions do
  @moduledoc false
  alias WorkhorseDomain.Identity.Scope

  @spec to_list(Scope.t() | term()) :: {:ok, [String.t()]} | {:error, :invalid_scope}
  def to_list(%Scope{permissions: permissions}) when is_binary(permissions) do
    permissions
    |> String.split(" ", trim: true)
    |> then(fn
      [] -> {:error, :invalid_scope}
      list -> {:ok, list}
    end)
  end

  def to_list(_), do: {:error, :invalid_scope}
end
