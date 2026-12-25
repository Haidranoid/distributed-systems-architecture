defmodule WorkhorseWorkers.Contracts.Tasks.Executable do
  @moduledoc """
  Defines the contract that all executable tasks must implements.
  """

  @callback execute(payload :: map) :: :ok | {:ok, term()} | {:error, term()}
end
