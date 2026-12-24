defmodule WorkhorseWorkers.Tasks.Posts.PublishPost do
  @moduledoc """
  PublishPost Task.
  """

  @behaviour WorkhorseWorkers.Tasks.Contracts.TaskExecutable

  @impl true
  def execute(_payload) do
    # Integration with posts service
    :ok
  end
end
