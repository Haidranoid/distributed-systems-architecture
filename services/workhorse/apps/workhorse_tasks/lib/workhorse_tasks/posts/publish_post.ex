defmodule WorkhorseTasks.Posts.PublishPost do
  @behaviour WorkhorseTasks.Behaviors.Task

  @impl true
  def execute(_payload) do
    # Integration with posts service
    :ok
  end
end
