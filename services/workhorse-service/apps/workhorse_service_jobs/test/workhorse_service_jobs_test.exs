defmodule WorkhorseServiceJobsTest do
  use ExUnit.Case, async: true
  alias WorkhorseServiceJobs.Repo
  doctest WorkhorseServiceJobs

  setup tags do
    pid =
      Ecto.Adapters.SQL.Sandbox.start_owner!(
        Repo,
        shared: not tags[:async]
      )

    on_exit(fn ->
      Ecto.Adapters.SQL.Sandbox.stop_owner(pid)
    end)

    :ok
  end

  test "greets the world" do
    assert WorkhorseServiceJobs.hello() == :world
  end
end
