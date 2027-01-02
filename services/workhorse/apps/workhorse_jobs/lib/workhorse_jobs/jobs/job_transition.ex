defmodule WorkhorseJobs.Jobs.JobTransition do
  @moduledoc false

  alias WorkhorseJobs.Jobs.JobStatus

  @type t :: %{required(JobStatus.t()) => [JobStatus.t()]}

  @transitions %{
    scheduled: [:queued, :canceled],
    queued: [:started, :canceled],
    started: [:completed, :failed, :stopped, :canceled],
    completed: [],
    failed: [],
    stopped: [],
    canceled: []
  }

  # @spec all() :: t()
  # def all, do: @transitions

  @spec valid?(term(), term()) :: boolean()
  def valid?(source, target) do
    JobStatus.valid?(source) and Enum.member?(transitions_from(source), target)
  end

  @spec transitions_from(term()) :: [JobStatus.t()]
  defp transitions_from(status) do
    Map.get(@transitions, status, [])
  end
end
