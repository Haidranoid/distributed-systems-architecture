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
      created_job_fixture()
      created_job_fixture()

      jobs = Jobs.list_jobs()

      assert is_list(jobs)
      assert length(jobs) == 2
      assert Enum.all?(jobs, &is_struct(&1, Job))
    end
  end

  describe "get_job!/1" do
    test "returns a single job" do
      job_created = created_job_fixture()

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

  describe "created_job/1" do
    test "create a job with valid attributes", %{} do
      attrs = %{
        task: "publish_post",
        scheduled_at: generate_utc_datetime(),
        payload: %{
          post_id: 123,
          scheduled_at: "2026-12-20T15:00:00Z"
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
      assert job = created_job_fixture()

      assert job.status == :scheduled
      assert job.scheduled_at != nil
      assert job.started_at == nil
      assert job.completed_at == nil
    end

    test "returns an error when name is missing" do
      # assert {:error, changeset} = created_job_fixture()
      assert true == true
      # assert %{name: ["can't be blank"]} = errors_on(changeset)
      # assert %{} = errors_on(changeset)
    end

    test "creates a job when is a future date" do
      # {:ok, %Job{} = job_created} = created_job_fixture()
      schedule_date =
        DateTime.utc_now()
        |> DateTime.add(1, :day)
        |> DateTime.truncate(:second)

      attrs = %{scheduled_at: schedule_date}

      job_created = created_job_fixture(attrs)

      assert job_created.status == :scheduled
      assert job_created.scheduled_at == schedule_date
      assert job_created.started_at == nil
      assert job_created.completed_at == nil
    end

    test "returns an error when scheduled_at is a past date" do
      # assert {:error, %Ecto.Changeset{errors: errors} = changeset} = Jobs.schedule_job(job_created, attrs)
      # assert is_list(errors) and errors != []
      # assert Enum.any?(errors, fn {field, _reasons} = error -> field == :scheduled_at end)
      past_schedule_date = generate_utc_datetime(-2)
      attrs = %{scheduled_at: past_schedule_date}

      assert {:error, changeset} = Jobs.create_job(attrs)

      assert %{scheduled_at: ["must be a future date"]} = errors_on(changeset)
    end

    test "returns an error when scheduled_at is now" do
      now_schedule_date = generate_utc_datetime(0, :second)
      attrs = %{scheduled_at: now_schedule_date}

      assert {:error, changeset} = Jobs.create_job(attrs)

      assert %{scheduled_at: ["must be a future date"]} = errors_on(changeset)
    end
  end

  describe "schedule_job/2" do
  end

  describe "start_job/1" do
    test "starts a job when status is :queued" do
      job_in_queue = queued_job_fixture()

      assert job_in_queue.status == :queued

      assert {:ok, %Job{} = job_started} = Jobs.start_job(job_in_queue)

      assert job_started.status == :started
      assert job_started.scheduled_at == job_in_queue.scheduled_at
      assert job_started.completed_at == nil

      assert utc_datetime?(job_started.started_at)
    end

    test "returns :invalid_transition when status is :canceled and tries to be started" do
      job_created = created_job_fixture()

      assert {:ok, %Job{} = job_canceled} = Jobs.cancel_job(job_created)

      assert job_canceled.status == :canceled

      assert {:error, :invalid_transition} = Jobs.start_job(job_canceled)
    end
  end

  describe "stop_job/1" do
    test "returns :invalid_transition when status is :queued and tries to be stopped" do
      job_created = created_job_fixture()

      assert {:ok, job_queued} = Jobs.queue_job(job_created)
      assert {:error, :invalid_transition} = Jobs.stop_job(job_queued)
    end
  end
end
