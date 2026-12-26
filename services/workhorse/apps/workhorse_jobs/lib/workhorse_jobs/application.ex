defmodule WorkhorseJobs.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      WorkhorseJobs.Repo,
      {
        DynamicSupervisor,
        strategy: :one_for_one, name: WorkhorseJobs.DynamicSupervisor
      }
      # Starts a worker by calling: WorkhorseJobs.Worker.start_link(arg)
      # {WorkhorseJobs.Worker, arg}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [
      strategy: :one_for_one,
      name: WorkhorseJobs.Supervisor
    ]

    case Supervisor.start_link(children, opts) do
      {:ok, pid} = result ->
        case WorkhorseJobs.start(:jobs) do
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
