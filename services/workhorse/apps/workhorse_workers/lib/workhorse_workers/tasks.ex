defmodule WorkhorseWorkers.Tasks do
  @moduledoc """
  Resolves task names to their implementation modules.
  """

  alias WorkhorseWorkers.Tasks.Registry

  @spec fetch(String.t()) :: {:ok, module()} | {:error, :invalid_task}
  def fetch(task_name) when is_binary(task_name) do
    case Map.fetch(Registry.all(), task_name) do
      {:ok, module} ->
        {:ok, module}

      :error ->
        {:error, :invalid_task}
    end
  end
end
