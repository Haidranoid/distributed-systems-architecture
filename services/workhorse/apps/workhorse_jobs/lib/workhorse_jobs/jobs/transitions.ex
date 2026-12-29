defmodule WorkhorseJobs.Jobs.Transitions do
  @moduledoc """
  Jobs transitions.
  """
  alias WorkhorseJobs.Jobs.Statuses

  @type t :: %{required(Statuses.t()) => [Statuses.t()]}

  @transitions %{
    scheduled: [:queued, :canceled],
    queued: [:started, :canceled],
    started: [:completed, :failed, :stopped, :canceled],
    completed: [],
    failed: [],
    stopped: [],
    canceled: []
  }

  @spec all() :: t()
  def all, do: @transitions

  @spec transitions_from(term()) :: [Statuses.t()]
  def transitions_from(status), do: Map.get(@transitions, status, [])

  @spec can_transition?(term(), term()) :: boolean()
  def can_transition?(current, target) do
    Statuses.valid?(current) and Enum.member?(transitions_from(current), target)
  end
end
