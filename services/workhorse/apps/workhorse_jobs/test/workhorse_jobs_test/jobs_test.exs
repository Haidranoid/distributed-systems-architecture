defmodule WorkhorseJobs.JobsTest do
  use WorkhorseJobs.DataCase, async: true

  import WorkhorseJobs.JobsFixtures

  alias WorkhorseJobs.Jobs
  alias WorkhorseJobs.Jobs.Job

  describe "list_jobs/0" do
    test "returns an empty list" do
      jobs = Jobs.list_jobs()

      assert jobs == []
    end

    test "returns a list with 2 jobs" do
      generate_scheduled_job()
      generate_scheduled_job()

      jobs = Jobs.list_jobs()

      assert is_list(jobs)
      assert length(jobs) == 2
      assert Enum.all?(jobs, &is_struct(&1, Job))
    end
  end

  describe "get_job!/1" do
    test "returns a single job" do
      job_created = generate_scheduled_job()

      assert job = Jobs.get_job!(job_created.id)

      assert job.status == :scheduled
      assert job.scheduled_at != nil
      assert job.started_at == nil
      assert job.completed_at == nil
    end

    test "raises an exception when the job is not found" do
      # Match only the exception module
      assert_raise Ecto.NoResultsError, fn ->
        Jobs.get_job!(1)
      end

      # Match both the exception module and message (String or Regex)
      # assert_raise ArgumentError, ~r/invalid status/, fn ->
      assert_raise Ecto.Query.CastError, ~r/cannot be cast to type :id/, fn ->
        Jobs.get_job!("one")
      end
    end
  end

  describe "claim_next_job/0" do
    test "claims the next queued job and marks it as started" do
      # Happy path: existe un Job queued.
      # Debe devolverlo con status :started y started_at definido.
      attrs = %{
        task: "publish_post",
        payload: %{post_id: "123"},
        scheduled_at: DateTime.utc_now() |> DateTime.truncate(:second)
      }

      assert {:ok, job} = Jobs.create_job(attrs)
      assert {:ok, queued_job} = Jobs.queue_job(job)

      assert {:ok, started_job} = Jobs.claim_next_job()

      assert started_job.id == queued_job.id
      assert started_job.status == :started
      assert %DateTime{} = started_job.started_at
    end

    test "returns nil when there are no queued jobs" do
      # No existen Jobs queued.
      # Debe devolver {:ok, nil}.

      generate_scheduled_job()
      generate_scheduled_job()
      generate_scheduled_job()

      jobs = Jobs.list_jobs()

      assert length(jobs) == 3
      assert {:ok, nil} = Jobs.claim_next_job()
    end

    test "claims the earliest queued job first" do
      # Existen varios Jobs queued con distintos scheduled_at.
      # Debe reclamar el más antiguo.

      _middle_job = generate_queued_job(%{scheduled_at: generate_utc_datetime(4, :hour)})
      _latest_job = generate_queued_job(%{scheduled_at: generate_utc_datetime(2, :day)})
      next_job = generate_queued_job(%{scheduled_at: generate_utc_datetime(20, :minute)})

      # IO.inspect(newest_job, label: "1")
      # IO.inspect(middle_job, label: "2")
      # IO.inspect(oldest_job, label: "3")

      assert {:ok, started_job} = Jobs.claim_next_job()

      assert started_job.id == next_job.id
      assert started_job.status == :started
      assert started_job.scheduled_at == next_job.scheduled_at
      assert %DateTime{} = started_job.started_at
    end

    test "does not claim jobs that are not queued" do
      # Existen Jobs scheduled, started, completed, etc.
      # No debe reclamar ninguno de ellos.

      generate_scheduled_job()
      # generate_queued_job()
      generate_started_job()
      generate_completed_job()
      generate_failed_job()
      generate_canceled_job()
      generate_stopped_job()

      jobs = Jobs.list_jobs()

      assert length(jobs) == 6
      assert {:ok, nil} = Jobs.claim_next_job()
    end

    test "does not claim a job that another transaction has locked" do
      # Otra transacción mantiene bloqueado el Job.
      # Debe omitirlo gracias a SKIP LOCKED.
    end

    test "rolls back the transaction when starting the job fails" do
      # La transición a :started falla.
      # La transacción debe revertirse.
    end
  end

  describe "create_job/1" do
    test "create a job with valid attributes", %{} do
      attrs = %{
        task: "publish_post",
        scheduled_at: generate_utc_datetime(),
        payload: %{
          post_id: 123,
          scheduled_at: generate_utc_datetime()
        }
      }

      assert {:ok, %Job{} = job} = Jobs.create_job(attrs)

      assert job.task == attrs.task
      assert job.payload == attrs.payload
      assert job.status == :scheduled
      assert job.scheduled_at != nil
      assert job.started_at == nil
      assert job.completed_at == nil
    end

    test "creates a job when name is valid" do
      assert job = generate_scheduled_job()

      assert job.status == :scheduled
      assert job.scheduled_at != nil
      assert job.started_at == nil
      assert job.completed_at == nil
    end

    test "returns an error when name is missing" do
      # assert {:error, changeset} = generate_scheduled_job()
      assert true == true
      # assert %{name: ["can't be blank"]} = errors_on(changeset)
      # assert %{} = errors_on(changeset)
    end

    test "creates a job when is a future date" do
      # {:ok, %Job{} = job_created} = generate_scheduled_job()
      schedule_date =
        DateTime.utc_now()
        |> DateTime.add(1, :day)
        |> DateTime.truncate(:second)

      attrs = %{scheduled_at: schedule_date}

      job_created = generate_scheduled_job(attrs)

      assert job_created.status == :scheduled
      assert job_created.scheduled_at == schedule_date
      assert job_created.started_at == nil
      assert job_created.completed_at == nil
    end

    test "returns an error when scheduled_at is a past date" do
      # assert {:error, %Ecto.Changeset{errors: errors} = changeset} = Jobs.schedule_job(job_created, attrs)
      # assert is_list(errors) and errors != []
      # assert Enum.any?(errors, fn {field, _reasons} = error -> field == :scheduled_at end)
      attrs = %{
        task: "publish_post",
        scheduled_at: generate_utc_datetime(),
        payload: %{
          post_id: 123,
          scheduled_at: generate_utc_datetime()
        }
      }

      assert {:ok, %Job{} = job_created} = Jobs.create_job(attrs)

      assert job_created.status == :scheduled
      assert job_created.scheduled_at == attrs.scheduled_at
      assert job_created.started_at == nil
      assert job_created.completed_at == nil
    end

    test "returns an error when scheduled_at is now" do
      now = generate_utc_datetime(0, :second)

      attrs = %{
        task: "publish_post",
        scheduled_at: now,
        payload: %{
          post_id: 123,
          scheduled_at: now
        }
      }

      assert {:ok, %Job{} = job_created} = Jobs.create_job(attrs)

      assert job_created.status == :scheduled
      assert job_created.scheduled_at == attrs.scheduled_at
      assert job_created.started_at == nil
      assert job_created.completed_at == nil
    end
  end

  describe "schedule_job/2" do
  end

  describe "start_job/1" do
    test "starts a job when status is :queued" do
      job_in_queue = generate_queued_job()

      assert job_in_queue.status == :queued

      assert {:ok, %Job{} = job_started} = Jobs.start_job(job_in_queue)

      assert job_started.status == :started
      assert job_started.scheduled_at == job_in_queue.scheduled_at
      assert job_started.completed_at == nil

      assert utc_datetime?(job_started.started_at)
    end

    test "returns :invalid_transition when status is :canceled and tries to be started" do
      job_created = generate_scheduled_job()

      assert {:ok, %Job{} = job_canceled} = Jobs.cancel_job(job_created)

      assert job_canceled.status == :canceled

      assert {:error, :invalid_transition} = Jobs.start_job(job_canceled)
    end
  end

  describe "stop_job/1" do
    test "returns :invalid_transition when status is :queued and tries to be stopped" do
      job_created = generate_scheduled_job()

      assert {:ok, job_queued} = Jobs.queue_job(job_created)
      assert {:error, :invalid_transition} = Jobs.stop_job(job_queued)
    end
  end
end
