defmodule WorkhorseServiceJobs.JobsTest do
  use WorkhorseServiceJobs.DataCase, async: true

  import WorkhorseServiceJobs.JobsFixtures

  alias WorkhorseServiceJobs.Jobs
  alias WorkhorseServiceJobs.Jobs.Job

  describe "list_jobs/0" do
    test "returns an empty list" do
      jobs = Jobs.list_jobs()

      assert jobs == []
    end

    test "returns a list with 2 jobs" do
      job_created_fixture(%{name: "Job 1"})
      job_created_fixture(%{name: "Job 2"})

      jobs = Jobs.list_jobs()

      assert is_list(jobs)
      assert length(jobs) == 2
      assert Enum.all?(jobs, &is_struct(&1, Job))
    end
  end

  describe "get_job!/1" do
    test "returns a single job" do
      job_created = job_created_fixture(%{name: "Public post"})

      assert job = Jobs.get_job!(job_created.id)

      assert job.name == "Public post"
      assert job.status == :created
      assert job.scheduled_at == nil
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

  describe "create_job/1" do
    test "creates a job with valid attributes" do
      attrs = %{name: "Generate report"}

      assert {:ok, %Job{} = job} = Jobs.create_job(attrs)

      assert job.name == "Generate report"
      assert job.status == :created
      assert job.scheduled_at == nil
      assert job.started_at == nil
      assert job.completed_at == nil
    end

    test "returns an error when name is missing" do
      assert {:error, changeset} = Jobs.create_job(%{})

      assert %{name: ["can't be blank"]} = errors_on(changeset)
    end
  end

  describe "schedule_job/2" do
    test "schedules a job with a future date" do
      {:ok, %Job{} = job_created} =
        Jobs.create_job(%{name: "Generate report"})

      schedule_date =
        DateTime.utc_now()
        |> DateTime.add(1, :day)
        |> DateTime.truncate(:second)

      attrs = %{scheduled_at: schedule_date}

      assert {:ok, %Job{} = job_scheduled} =
               Jobs.schedule_job(job_created, attrs)

      assert job_scheduled.name == "Generate report"
      assert job_scheduled.status == :scheduled
      assert job_scheduled.scheduled_at == schedule_date
      assert job_scheduled.started_at == nil
      assert job_scheduled.completed_at == nil
    end

    test "returns an error when scheduled_at is in the past date" do
      job_created = job_created_fixture()
      past_schedule_date = utc_date_fixture(-2)

      attrs = %{scheduled_at: past_schedule_date}

      # assert {:error, %Ecto.Changeset{errors: errors} = changeset} = Jobs.schedule_job(job_created, attrs)
      # assert is_list(errors) and errors != []
      # assert Enum.any?(errors, fn {field, _reasons} = error -> field == :scheduled_at end)

      assert {:error, changeset} = Jobs.schedule_job(job_created, attrs)

      assert %{scheduled_at: ["must be a future date"]} = errors_on(changeset)
    end

    test "returns an error when scheduled_at is equal to the present" do
      job_created = job_created_fixture()
      now_schedule_date = utc_date_fixture(0, :second)

      attrs = %{scheduled_at: now_schedule_date}

      assert {:error, changeset} = Jobs.schedule_job(job_created, attrs)

      assert %{scheduled_at: ["must be a future date"]} = errors_on(changeset)
    end
  end

  describe "start_job/1" do
    test "starts a job with status equal to :queued" do
      job_in_queue = job_queued_fixture()

      assert job_in_queue.status == :queued

      assert {:ok, %Job{} = job_started} = Jobs.start_job(job_in_queue)

      assert job_started.name == "Generate report"
      assert job_started.status == :started
      assert job_started.scheduled_at == job_in_queue.scheduled_at
      assert job_started.completed_at == nil

      assert utc_datetime?(job_started.started_at)
    end

    test "returns :invalid_transition when job.status is :scheduled and tries to be started" do
      job_scheduled = job_scheduled_fixture()

      assert job_scheduled.status == :scheduled

      assert {:error, :invalid_transition} = Jobs.start_job(job_scheduled)
    end

    test "returns :invalid_transition when job.status is :canceled and tries to be started" do
      job_created = job_created_fixture()

      assert {:ok, %Job{status: status} = job_canceled} = Jobs.cancel_job(job_created)

      assert status == :canceled

      assert {:error, :invalid_transition} = Jobs.start_job(job_created)
    end
  end

  describe "stop_job/1" do
    test "returns :invalid_transition when job.status is :created and tries to be stopped" do
      job_created = job_created_fixture()

      assert {:error, :invalid_transition} = Jobs.stop_job(job_created)
    end
  end
end
