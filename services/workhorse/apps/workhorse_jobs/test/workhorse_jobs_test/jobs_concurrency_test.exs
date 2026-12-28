defmodule WorkhorseJobsTest.JobsConcurrencyTest do
  use WorkhorseJobs.DataCase, async: false

  alias WorkhorseJobs.Jobs
  alias WorkhorseJobs.Jobs.Job

  describe "claim_next_job/0 concurrency" do
    test "does not claim a job that another transaction has locked - v2" do
      queued_job =
        unboxed_run(fn ->
          attrs = %{
            task: "publish_post",
            scheduled_at: generate_utc_datetime(0, :second),
            payload: %{
              post_id: 123
            }
          }

          {:ok, job} = Jobs.create_job(attrs)
          {:ok, queued_job} = Jobs.queue_job(job)

          queued_job
        end)

      on_exit_unboxed(fn ->
        case Repo.get(Job, queued_job.id) do
          nil -> :ok
          job -> Repo.delete!(job)
        end
      end)

      test_pid = self()

      locker =
        Task.async(fn ->
          unboxed_run(fn ->
            Repo.transaction(fn ->
              locked_job =
                Repo.one(
                  from(job in Job,
                    where: job.id == ^queued_job.id,
                    lock: "FOR UPDATE"
                  )
                )

              send(test_pid, {:job_locked, locked_job})

              receive do
                :release -> :ok
              end
            end)
          end)
        end)

      assert_receive {:job_locked, locked_job}
      assert locked_job.id == queued_job.id

      assert {:ok, nil} = Jobs.claim_next_job()

      send(locker.pid, :release)
      assert {:ok, :ok} = Task.await(locker)

      unboxed_run(fn ->
        assert {:ok, started_job} = Jobs.claim_next_job()

        assert started_job.id == queued_job.id
        assert started_job.status == :started

        Repo.delete!(Repo.get!(Job, queued_job.id))
      end)
    end

    test "does not claim a job that another transaction has locked" do
      # Create and persist a queued Job outside the test transaction.
      queued_job =
        Sandbox.unboxed_run(Repo, fn ->
          attrs = %{
            task: "publish_post",
            payload: %{
              post_id: 123
            },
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
      Sandbox.unboxed_run(Repo, fn ->
        assert {:ok, started_job} = Jobs.claim_next_job()

        assert started_job.id == queued_job.id
        assert started_job.status == :started

        # Cleanup using the same connection.
        Repo.delete!(Repo.get!(Job, queued_job.id))
      end)
    end
  end
end
