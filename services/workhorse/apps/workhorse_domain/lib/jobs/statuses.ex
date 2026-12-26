defmodule WorkhorseDomain.Jobs.Statuses do
  @moduledoc """
  Jobs statuses.  
  """
  @type t ::
          :scheduled
          | :queued
          | :started
          | :completed
          | :failed
          | :canceled
          | :stopped

  @statuses [
    :scheduled,
    :queued,
    :started,
    :completed,
    :failed,
    :canceled,
    :stopped
  ]

  @spec all() :: [t()]
  def all, do: @statuses

  for status <- @statuses do
    def unquote(status)(), do: unquote(status)
  end
end
