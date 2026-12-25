defmodule WorkhorseWorkers.Schedulers.Jobs do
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
    # Buscar Jobs :queued
    # Delegar su ejecución
    Logger.info("Scheduler cycle executed: Jobs.list_jobs_in_queue()")

    Jobs.list_jobs_in_queue()
    |> Enum.each(fn job ->
      case Jobs.start_job(job) do
        {:ok, started_job} ->
          Logger.info("Job #{started_job.id} successfully started")

        {:error, reason} ->
          Logger.error("Failed to start Job #{job.id}: #{inspect(reason)}")
      end
    end)

    schedule_work()
    {:noreply, state}
  end
end
