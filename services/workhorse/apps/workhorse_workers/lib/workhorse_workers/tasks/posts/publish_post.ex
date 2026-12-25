defmodule WorkhorseWorkers.Tasks.Posts.PublishPost do
  @moduledoc """
  PublishPostTask.
  """

  @behaviour WorkhorseWorkers.Contracts.Tasks.Executable

  @impl true
  def execute(_payload) do
    # Integration with posts service
    :ok
  end
end
