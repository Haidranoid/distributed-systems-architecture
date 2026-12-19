defmodule WorkhorseSchedulers.Schedulers do
  alias WorkhorseSchedulers.Schedulers.Jobs

  @supervisor WorkhorseSchedulers.Schedulers.DynamicSupervisor

  def start(:jobs) do
    DynamicSupervisor.start_child(@supervisor, Jobs)
  end
end
