defmodule WorkhorseWorkers.Schedulers.JobsScheduler do
  @moduledoc false

  use GenServer

  alias WorkhorseJobs.Jobs
  alias WorkhorseJobs.Jobs.Job
  alias WorkhorseWorkers.Tasks
  require Logger

  @interval :timer.seconds(5)

  def start_link(opts \\ []) do
    GenServer.start_link(__MODULE__, opts)
  end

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

  defp schedule_work do
    Process.send_after(self(), :work, @interval)
  end

  defp process_work do
    Logger.info("Scheduler cycle executed")

    Jobs.list_jobs_in_queue()
    |> Enum.each(&start_job/1)
  end

  defp start_job(%Job{} = job) do
    case Jobs.start_job(job) do
      {:ok, started_job} ->
        Logger.info("Job #{started_job.id} successfully started")

        # process =
        Task.Supervisor.start_child(
          WorkhorseWorkers.TaskSupervisor,
          fn ->
            result = run_job(started_job)
            process_job_result(started_job, result)
          end
        )
        |> case do
          {:ok, _pid} ->
            :ok

          {:error, reason} ->
            Logger.error("Failed to spawn Job #{started_job.id}: #{inspect(reason)}")
        end

      {:error, reason} ->
        Logger.error("Failed to start Job #{job.id}: #{inspect(reason)}")
    end
  end

  defp execute_job(%Job{} = job) do
    case Tasks.fetch(job.task) do
      {:ok, module} ->
        module.execute(job.payload)

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp process_job_result(%Job{} = job, result) do
    case result do
      :ok ->
        Jobs.complete_job(job)

      {:ok, _result} ->
        Jobs.complete_job(job)

      {:error, reason} ->
        Logger.error("Job #{job.id} execution failed: #{inspect(reason)}")
        Jobs.fail_job(job)

      _ ->
        Logger.error("Job #{job.id} returned an unexpected result: #{inspect(result)}")
        Jobs.fail_job(job)
    end
    |> then(&finalize_job(job, &1))
  end

  defp run_job(%Job{} = job) do
    execute_job(job)
  rescue
    error ->
      Logger.error(
        "Job #{job.id} raised an exception: #{Exception.format(:error, error, __STACKTRACE__)}"
      )

      {:error, error}
  catch
    kind, reason ->
      Logger.error("Job #{job.id} terminated unexpectedly: #{inspect({kind, reason})}")

      {:error, {kind, reason}}
  end

  defp finalize_job(%Job{} = job, result) do
    case result do
      {:ok, updated_job} ->
        Logger.info("Job #{updated_job.id} status updated to #{updated_job.status}")

      {:error, reason} ->
        Logger.error("Failed to finalize Job #{job.id}: #{inspect(reason)}")
    end
  end

  # defp run_job(%Job{} = job) do
  #   try do
  #     execute_job(job)
  #   rescue
  #     error ->
  #       Logger.error(
  #         "Job #{job.id} raised an exception: #{Exception.format(:error, error, __STACKTRACE__)}"
  #       )
  #
  #       {:error, error}
  #   catch
  #     kind, reason ->
  #       Logger.error("Job #{job.id} terminated unexpectedly: #{inspect({kind, reason})}")
  #
  #       {:error, {kind, reason}}
  #   end
  # end
end
