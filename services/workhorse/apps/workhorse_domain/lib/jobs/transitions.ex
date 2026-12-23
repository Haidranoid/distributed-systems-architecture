defmodule WorkhorseDomain.Jobs.Transitions do
  @moduledoc """
  Jobs transitions.
  """
  alias WorkhorseDomain.Jobs.Statuses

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
end
