defmodule WorkhorseService.Utils do
  @moduledoc false

  def auth do
    quote do
      import WorkhorseService.Auth.Utils
    end
  end

  def messaging do
    quote do
      import WorkhorseService.Messaging.Utils
    end
  end

  @doc """
  When used, dispatch to the appropriate utils auth/messaging/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
