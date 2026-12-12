defmodule WorkhorseServiceDomain.Jobs.JobStatus do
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

  @transitions %{
    created: [:scheduled, :queued, :canceled],
    scheduled: [:queued, :canceled],
    queued: [:running, :canceled],
    running: [:successful, :failed, :stopped],
    stopped: [],
    successful: [],
    failed: [],
    canceled: []
  }

  @spec all() :: [t()]
  def all, do: @statuses

  @spec valid?(term()) :: boolean()
  def valid?(status), do: status in @statuses

  @spec transitions_from(term()) :: [t()]
  def transitions_from(status), do: Map.get(@transitions, status, [])

  @spec can_transition?(t(), t()) :: boolean()
  def can_transition?(current, target),
    do: valid?(current) and transitions_from(current) |> Enum.member?(target)
end
