defmodule WorkhorseDomain.Jobs.Transitions do
  alias WorkhorseDomain.Jobs.Statuses

  @type t :: %{required(Statuses.t()) => [Statuses.t()]}

  @transitions %{
    created: [:scheduled, :canceled],
    scheduled: [:queued, :canceled],
    queued: [:started, :canceled],
    started: [:completed, :failed, :stopped, :canceled],
    completed: [],
    failed: [],
    stopped: [],
    canceled: []
  }

  @spec all() :: t()
  def all(), do: @transitions
end
