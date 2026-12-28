defmodule WorkhorseJobs.Schedulers.EnqueueDueJobs do
  @moduledoc false

  use GenServer

  alias WorkhorseJobs.Jobs
  require Logger

  @interval :timer.seconds(5)

  # Client API
  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  # Private functions
  defp schedule_work do
    Process.send_after(self(), :work, @interval)
  end

  # GenServer Callbacks
  @impl true
  def init(_opts) do
    schedule_work()
    {:ok, %{}}
  end

  @impl true
  def handle_info(:work, state) do
    try do
      process_work()
    after
      schedule_work()
    end

    {:noreply, state}
  end

  defp process_work do
    Logger.info("Scheduler cycle executed: Jobs.list_jobs_due()")

    DateTime.utc_now()
    |> DateTime.truncate(:second)
    |> Jobs.list_jobs_due()
    |> Enum.each(fn job ->
      case Jobs.queue_job(job) do
        {:ok, queued_job} ->
          Logger.info("Job #{queued_job.id} successfully queued")

        {:error, reason} ->
          Logger.error("Failed to queue Job #{job.id}: #{inspect(reason)}")
      end
    end)
  end
end
