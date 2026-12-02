defmodule WorkhorseService.Accounts.Scope do
  # Forces callers to provide :user_id when creating the struct
  @enforce_keys [:user_id]

  defstruct [:user_id, :username, :role, permissions: []]
end
