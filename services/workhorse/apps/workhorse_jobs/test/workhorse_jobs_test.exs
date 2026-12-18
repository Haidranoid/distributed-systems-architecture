defmodule WorkhorseJobsTest do
  use ExUnit.Case, async: true
  alias WorkhorseJobs.Repo
  alias WorkhorseJobs.Jobs.Job

  doctest WorkhorseJobs

  setup tags do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(Repo, shared: not tags[:async])
    on_exit(fn -> Ecto.Adapters.SQL.Sandbox.stop_owner(pid) end)

    :ok
  end

  test "greets the world" do
    assert WorkhorseJobs.hello() == :world
  end

  test "returns the list of jobs" do
    result = WorkhorseJobs.Jobs.list_jobs()

    assert is_list(result)
    assert Enum.all?(result, &is_struct(&1, Job))
  end
end
