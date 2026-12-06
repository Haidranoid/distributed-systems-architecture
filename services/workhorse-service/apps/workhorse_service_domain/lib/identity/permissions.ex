defmodule WorkhorseServiceDomain.Identity.Permissions do
  def to_list(scope) when is_binary(scope) do
    permissions = String.split(scope, " ", trim: true)

    if permissions != [] do
      {:ok, permissions}
    else
      {:error, :invalid_scope}
    end
  end

  def to_list(_), do: {:error, :invalid_scope}
end
