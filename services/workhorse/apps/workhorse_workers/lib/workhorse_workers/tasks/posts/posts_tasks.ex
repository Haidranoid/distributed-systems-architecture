defmodule WorkhorseWorkers.Tasks.Posts.PostsTasks do
  @moduledoc """
  Posts Tasks.
  """

  @posts_tasks %{
    "publish_post" => WorkhorseWorkers.Tasks.Posts.PublishPost
  }

  def all, do: @posts_tasks
end
