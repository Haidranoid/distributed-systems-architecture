defmodule WorkhorseWorkers.Registry do
  @moduledoc """
  Resolves task names to their implementation modules.
  """

  @tasks %{
    "publish_post" => WorkhorseTasks.Posts.PublishPost
  }

  @spec fetch(String.t()) :: {:ok, module()} | {:error, :invalid_task}
  def fetch(task_name) when is_binary(task_name) do
    case Map.fetch(@tasks, task_name) do
      {:ok, module} ->
        {:ok, module}

      :error ->
        {:error, :invalid_task}
    end
  end
end
