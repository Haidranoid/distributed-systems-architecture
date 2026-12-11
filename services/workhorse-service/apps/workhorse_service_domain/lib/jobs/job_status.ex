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

  @doc """
  Returns all the valid job statuses.

  ## Examples

     iex> WorkhorseServiceDomain.Jobs.Status.all()
     [:created, :scheduled, :queued, :running, :successful, :failed, :canceled, :stopped]

  """
  @spec all() :: [t()]
  def all, do: @statuses

  @doc false
  @spec valid?(term()) :: boolean()
  def valid?(status), do: status in @statuses

  @doc false
  @spec transitions(term()) :: [t()]
  def transitions(status), do: Map.get(@transitions, status, [])
end
