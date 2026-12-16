defmodule WorkhorseServiceDomain.Jobs.Statuses do
  @type t ::
          :created
          | :scheduled
          | :queued
          | :started
          | :successful
          | :failed
          | :canceled
          | :stopped

  @statuses [
    :created,
    :scheduled,
    :queued,
    :started,
    :successful,
    :failed,
    :canceled,
    :stopped
  ]

  @spec all() :: [t()]
  def all, do: @statuses
end
