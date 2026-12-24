defmodule WorkhorseWorkers.Tasks.Posts.PublishPost do
  @moduledoc """
  PublishPost Task.
  """

  alias WorkhorseWorkers.Tasks.Posts.PublishPost

  @behaviour WorkhorseWorkers.Tasks.Contracts.TaskBehavior

  @impl true
  def execute(_payload) do
    # Integration with posts service
    :ok
  end
end
