defmodule WorkhorseService.Identity.Scope do
  # Forces callers to provide :user_id when creating the struct
  # @enforce_keys [:user_id]
  @enforce_keys [:username]

  defstruct [
    :username,
    :email,
    :role,
    permissions: []
  ]
end
