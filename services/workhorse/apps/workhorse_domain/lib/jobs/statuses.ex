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
end
