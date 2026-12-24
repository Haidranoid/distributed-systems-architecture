defmodule WorkhorseWorkers.Schedulers do
  @moduledoc false

  alias WorkhorseWorkers.Schedulers.Jobs

  @supervisor WorkhorseWorkers.Schedulers.DynamicSupervisor

  def start(:jobs) do
    DynamicSupervisor.start_child(@supervisor, Jobs)
  end
end
