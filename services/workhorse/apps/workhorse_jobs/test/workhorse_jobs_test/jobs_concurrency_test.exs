defmodule WorkhorseJobsTest.JobsConcurrencyTest do
  use WorkhorseJobs.DataCase, async: false

  import Ecto.Query

  alias Ecto.Adapters.SQL.Sandbox
  alias WorkhorseJobs.Jobs
  alias WorkhorseJobs.Jobs.Job
  alias WorkhorseJobs.Repo

  describe "claim_next_job/0 concurrency" do
    test "does not claim a job that another transaction has locked" do
      # Create and persist a queued Job outside the test transaction.
      queued_job =
        Sandbox.unboxed_run(Repo, fn ->
          attrs = %{
            task: "publish_post",
            payload: %{post_id: "123"},
            scheduled_at:
              DateTime.utc_now()
              |> DateTime.truncate(:second)
          }

          {:ok, job} = Jobs.create_job(attrs)
          {:ok, queued_job} = Jobs.queue_job(job)

          queued_job
        end)

      test_pid = self()

      # Start another process and lock the Job.
      locker =
        Task.async(fn ->
          Sandbox.unboxed_run(Repo, fn ->
            Repo.transaction(fn ->
              locked_job =
                Repo.one(
                  from(job in Job,
                    where: job.id == ^queued_job.id,
                    lock: "FOR UPDATE"
                  )
                )

              send(test_pid, {:job_locked, locked_job})

              # Keep the transaction open until the test releases it.
              receive do
                :release -> :ok
              end
            end)
          end)
        end)

      assert_receive {:job_locked, locked_job}
      assert locked_job.id == queued_job.id

      # SKIP LOCKED should skip the locked Job.
      assert {:ok, nil} = Jobs.claim_next_job()

      # Release the lock.
      send(locker.pid, :release)
      assert {:ok, :ok} = Task.await(locker)

      # The Job should now be available.
      assert {:ok, started_job} = Jobs.claim_next_job()

      assert started_job.id == queued_job.id
      assert started_job.status == :started
    end
  end
end
