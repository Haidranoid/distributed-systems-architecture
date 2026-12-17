defmodule WorkhorseServiceDomain.Jobs.Transitions do
  alias WorkhorseServiceDomain.Jobs.Statuses

  @type t :: %{Statuses.t() => [Statuses.t()]}

  @transitions %{
    created: [:scheduled, :queued, :canceled],
    scheduled: [:queued, :canceled],
    queued: [:started, :canceled],
    started: [:successful, :failed, :stopped],
    stopped: [],
    successful: [],
    failed: [],
    canceled: []
  }

  @spec all() :: t()
  def all, do: @transitions
end
