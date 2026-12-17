defmodule WorkhorseServiceDomain.Jobs.Statuses do
  @type t ::
          :created
          | :scheduled
          | :queued
          | :started
          | :completed
          | :failed
          | :canceled
          | :stopped

  @statuses [
    :created,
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
