defmodule WorkhorseSchedulers.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {
        DynamicSupervisor,
        strategy: :one_for_one, name: WorkhorseSchedulers.Schedulers.DynamicSupervisor
      }
      # Starts a worker by calling: WorkhorseSchedulers.Worker.start_link(arg)
      # {WorkhorseSchedulers.Worker, arg}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [
      strategy: :one_for_one,
      name: WorkhorseSchedulers.Supervisor
    ]

    Supervisor.start_link(children, opts)
  end
end
