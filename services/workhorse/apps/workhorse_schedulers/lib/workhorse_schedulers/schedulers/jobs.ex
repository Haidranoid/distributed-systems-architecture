defmodule WorkhorseSchedulers.Schedulers.Jobs do
  use GenServer

  require Logger

  alias WorkhorseJobs.Jobs

  @interval :timer.seconds(5)

  # Client API
  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  # GenServer Callbacks
  @impl true
  def init(_opts) do
    schedule_work()
    {:ok, %{}}
  end

  @impl true
  def handle_info(:work, state) do
    Logger.info("Scheduler cycle executed")

    Jobs.list_due_jobs(now())
    |> Enum.each(&queue_job/1)

    schedule_work()

    {:noreply, state}
  end

  # Private functions
  defp now do
    DateTime.utc_now()
    |> DateTime.truncate(:second)
  end

  defp schedule_work do
    Process.send_after(self(), :work, @interval)
  end

  defp queue_job(job) do
    case Jobs.queue_job(job) do
      {:ok, queue_job} ->
        Logger.info("Job #{queue_job.id} successfully queued")

      {:error, reason} ->
        Logger.error("Failed to queue Job #{job.id}: #{inspect(reason)}")
    end
  end
end
