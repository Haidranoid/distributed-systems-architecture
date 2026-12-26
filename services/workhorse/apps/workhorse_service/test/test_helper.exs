# workhorse_service/test/test_helper.exs

ExUnit.start(max_cases: 4)
Ecto.Adapters.SQL.Sandbox.mode(WorkhorseService.Repo, :manual)
