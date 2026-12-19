defmodule WorkhorseTasks.Posts.PublishPost do
  @behaviour WorkhorseTasks.Task

  @impl true
  def execute(_payload) do
    # Integration with posts service
    :ok
  end
end
