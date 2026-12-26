defmodule WorkhorseJobs do
  @moduledoc """
  Provides lifecycle management for WorkhorseJobs.
  """

  alias WorkhorseJobs.Jobs.EnqueueDueScheduler

  @supervisor WorkhorseJobs.DynamicSupervisor

  @doc """
  Starts the requested scheduler.
  """
  @spec start(:jobs) :: DynamicSupervisor.on_start_child()
  def start(:jobs) do
    case find_scheduler(:jobs) do
      nil ->
        DynamicSupervisor.start_child(@supervisor, EnqueueDueScheduler)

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

  defp find_scheduler(:jobs) do
    @supervisor
    |> DynamicSupervisor.which_children()
    |> Enum.find_value(fn
      {_, pid, :worker, [EnqueueDueScheduler]} when is_pid(pid) ->
        pid

      _ ->
        nil
    end)
  end
end
