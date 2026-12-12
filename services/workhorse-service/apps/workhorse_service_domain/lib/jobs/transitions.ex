defmodule WorkhorseServiceDomain.Jobs.Transitions do
  alias WorkhorseServiceDomain.Jobs.Statuses

  @type t :: %{Statuses.t() => [Statuses.t()]}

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

  @spec all() :: t()
  def all, do: @transitions

  @spec valid?(term()) :: boolean()
  def valid?(transition), do: Map.has_key?(@transitions, transition)
end
