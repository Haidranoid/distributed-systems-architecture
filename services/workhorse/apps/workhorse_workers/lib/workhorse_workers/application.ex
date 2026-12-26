defmodule WorkhorseWorkers.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    :ok = WorkhorseWorkers.Schedulers.recover()

    children = [
      {
        DynamicSupervisor,
        strategy: :one_for_one, name: WorkhorseWorkers.Schedulers.DynamicSupervisor
      },
      {
        Task.Supervisor,
        name: WorkhorseWorkers.TaskSupervisor
      }
      # Starts a worker by calling: WorkhorseWorkers.Worker.start_link(arg)
      # {WorkhorseWorkers.Worker, arg}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [
      strategy: :one_for_one,
      name: WorkhorseWorkers.Supervisor
    ]

    case Supervisor.start_link(children, opts) do
      {:ok, pid} = result ->
        case WorkhorseWorkers.Schedulers.start(:jobs) do
          {:ok, _scheduler_pid} ->
            result

          {:error, reason} ->
            Supervisor.stop(pid)
            {:error, reason}
        end

      error ->
        error
    end
  end
end
