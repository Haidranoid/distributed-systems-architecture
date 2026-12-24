defmodule WorkhorseWorkers.Tasks.Registry do
  @moduledoc """
  Tasks Registry context.
  """

  alias WorkhorseWorkers.Tasks.Posts.PostsTasks

  def all, do: PostsTasks.all()
end
