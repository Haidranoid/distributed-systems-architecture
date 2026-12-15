defmodule WorkhorseServiceJobsTest do
  use ExUnit.Case, async: true
  alias WorkhorseServiceJobs.Repo
  alias WorkhorseServiceJobs.Jobs.Job

  doctest WorkhorseServiceJobs

  setup tags do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(Repo, shared: not tags[:async])
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)

    :ok
  end

  test "greets the world" do
    assert WorkhorseServiceJobs.hello() == :world
  end

  test "returns the list of jobs" do
    result = WorkhorseServiceJobs.Jobs.list_jobs()

    assert is_list(result)
    assert Enum.all?(result, &is_struct(&1, Job))
  end
end
