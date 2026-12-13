defmodule WorkhorseServiceJobs.JobsTest do
  use WorkhorseServiceJobs.DataCase, async: true

  alias WorkhorseServiceJobs.Jobs
  alias WorkhorseServiceJobs.Jobs.Job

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
end
