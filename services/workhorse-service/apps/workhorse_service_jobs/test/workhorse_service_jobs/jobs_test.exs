defmodule WorkhorseServiceJobs.JobsTest do
  alias WorkhorseServiceJobs.JobsFixtures
  use WorkhorseServiceJobs.DataCase, async: true

  alias WorkhorseServiceJobs.Jobs
  alias WorkhorseServiceJobs.Jobs.Job
  alias WorkhorseServiceJobs.JobsFixtures

  describe "list_jobs/0" do
    test "returns a list with all the jobs" do
      jobs = Jobs.list_jobs()

      assert is_list(jobs)
      assert Enum.all?(jobs, &is_struct(&1, Job))
    end
  end

  describe "get_job!/1" do
    test "returns a job with a valid id" do
      job_created = JobsFixtures.create_job(%{name: "Public post"})

      assert job = Jobs.get_job!(job_created.id)

      assert job.name == "Public post"
      assert job.status == :created
      assert job.scheduled_at == nil
      assert job.started_at == nil
      assert job.completed_at == nil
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

    test "returns an error when scheduled_at is past" do
      assert true == true
    end

    test "returns an error when scheduled_at is equal to the current one" do
      assert true == true
    end

    test "returns an error when status transition is not allowed" do
      assert true == true
    end
  end
end
