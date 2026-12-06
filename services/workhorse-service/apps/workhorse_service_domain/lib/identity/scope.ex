defmodule WorkhorseServiceDomain.Identity.Scope do
  alias WorkhorseServiceDomain.Identity.Roles

  @enforce_keys [:user_id]

  @type t :: %__MODULE__{
          user_id: String.t(),
          username: String.t() | nil,
          roles: [Roles.t()],
          permissions: [String.t()]
        }

  defstruct [
    :user_id,
    :username,
    roles: [],
    permissions: []
  ]
end
