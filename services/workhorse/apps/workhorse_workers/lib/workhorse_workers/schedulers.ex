defmodule WorkhorseWorkers.Schedulers do
  @moduledoc """
  Provides lifecycle management for Workhorse schedulers.
  """

  alias WorkhorseJobs.Jobs
  alias WorkhorseWorkers.Schedulers.JobsScheduler

  require Logger

  @supervisor WorkhorseWorkers.Schedulers.DynamicSupervisor

  @doc """
  Starts the requested scheduler.
  """
  @spec start(:jobs) :: DynamicSupervisor.on_start_child()
  def start(:jobs) do
    case find_scheduler(:jobs) do
      nil ->
        DynamicSupervisor.start_child(@supervisor, JobsScheduler)

      pid ->
        {:error, {:already_started, pid}}
    end
  end

  @doc """
  Stops the requested scheduler.
  """
  @spec stop(:jobs) :: :ok | {:error, :not_found}
  def stop(:jobs) do
    case find_scheduler(:jobs) do
      nil ->
        {:error, :not_found}

      pid ->
        DynamicSupervisor.terminate_child(@supervisor, pid)
    end
  end

  @doc """
  Restarts the requested scheduler.
  """
  @spec restart(:jobs) :: DynamicSupervisor.on_start_child()
  def restart(:jobs) do
    stop(:jobs)
    start(:jobs)
  end

  @doc """
  Recovers Jobs that remained in the started state.
  """
  @spec recover() :: :ok
  def recover do
    Logger.info("Recovering Jobs left in :started state")

    Jobs.list_jobs_started()
    |> Enum.each(&recover_job/1)
  end

  defp recover_job(job) do
    case Jobs.fail_job(job) do
      {:ok, failed_job} ->
        Logger.warning("Job #{failed_job.id} recovered and marked as failed")

      {:error, reason} ->
        Logger.error("Failed to recover Job #{job.id}: #{inspect(reason)}")
    end
  end

  defp find_scheduler(:jobs) do
    @supervisor
    |> DynamicSupervisor.which_children()
    |> Enum.find_value(fn
      {_, pid, :worker, [JobsScheduler]} when is_pid(pid) ->
        pid

      _ ->
        nil
    end)
  end
end
