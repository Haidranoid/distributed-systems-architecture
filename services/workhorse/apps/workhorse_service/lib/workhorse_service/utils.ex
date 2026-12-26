defmodule WorkhorseService.Utils do
  @moduledoc """
  The entrypoint for defining your interface, such
  as utils, _, _, and so on.

  This can be used in your application as:

      use WorkhorseService.Utils, :core
      use WorkhorseService.Utils, :auth

  The definitions below will be executed for every _,
  _, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  def core do
    quote do
      import WorkhorseService.Utils.Core
    end
  end

  def auth do
    quote do
      import WorkhorseService.Utils.Auth.Jwt

      unquote(core())
    end
  end

  # def messaging do
  #   quote do
  #     import WorkhorseService.Messaging.Utils
  #   end
  # end

  @doc """
  When used, dispatch to the appropriate utils auth/messaging/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
