defmodule WorkhorseServiceDomain.Identity.Permissions do
  @error_message :invalid_scope

  @spec to_list(String.t() | term()) :: {:ok, [String.t()]} | {:error, :invalid_scope}
  def to_list(scope) when is_binary(scope) do
    permissions = String.split(scope, " ", trim: true)

    if permissions != [] do
      {:ok, permissions}
    else
      {:error, @error_message}
    end
  end

  def to_list(_), do: {:error, @error_message}
end
