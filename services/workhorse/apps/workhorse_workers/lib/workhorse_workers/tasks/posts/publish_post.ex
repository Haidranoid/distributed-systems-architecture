defmodule WorkhorseWorkers.Tasks.Posts.PublishPost do
  @moduledoc false

  @behaviour WorkhorseWorkers.Tasks.Executable

  @impl true
  def execute(_payload) do
    # Integration with posts service
    :ok
  end
end
