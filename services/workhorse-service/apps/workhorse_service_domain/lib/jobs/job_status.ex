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

  @spec all_transitions() :: map()
  def all_transitions(), do: @transitions

  @spec valid?(term()) :: boolean()
  def valid?(status), do: status in @statuses

  @spec transitions(term()) :: [t()]
  def transitions(status), do: Map.get(@transitions, status, [])

  @spec can_transition?(t(), t()) :: boolean()
  def can_transition?(current, target),
    do: valid?(current) and Enum.member?(transitions(current), target)
end
