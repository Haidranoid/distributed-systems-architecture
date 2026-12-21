defmodule WorkhorseService.Utils do
  def auth do
    quote do
      import WorkhorseService.Utils.AuthUtils
    end
  end

  def messaging do
    quote do
      import WorkhorseService.Utils.MessagingUtils
    end
  end

  @doc """
  When used, dispatch to the appropriate utils auth/messaging/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
