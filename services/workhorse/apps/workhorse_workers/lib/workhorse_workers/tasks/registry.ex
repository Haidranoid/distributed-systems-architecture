defmodule WorkhorseWorkers.Tasks.Registry do
  @moduledoc """
  Resolves task names to their implementation modules.
  """

  alias WorkhorseWorkers.Tasks.Posts.PostsTasks

  @tasks [
           PostsTasks.all()
         ]
         |> Enum.reduce(%{}, &Map.merge/2)

  def all, do: @tasks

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
