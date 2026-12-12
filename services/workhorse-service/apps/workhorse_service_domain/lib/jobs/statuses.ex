defmodule WorkhorseServiceDomain.Jobs.Statuses do
  @type t ::
          :created
          | :scheduled
          | :queued
          | :running
          | :successful
          | :failed
          | :canceled
          | :stopped

  @statuses [
    :created,
    :scheduled,
    :queued,
    :running,
    :successful,
    :failed,
    :canceled,
    :stopped
  ]

  @spec all() :: [t()]
  def all, do: @statuses

  @spec valid?(term()) :: boolean()
  def valid?(status), do: status in @statuses
end
