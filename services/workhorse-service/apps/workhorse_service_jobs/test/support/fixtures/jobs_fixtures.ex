defmodule WorkhorseServiceJobs.JobsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `WorkhorseServiceJobs.Jobs` context.
  """

  alias WorkhorseServiceJobs.Jobs

  @doc """
  Generate a job.
  """
  def create_job(attrs \\ %{name: "Generate report"}) do
    {:ok, job} =
      attrs
      |> Jobs.create_job()

    job
  end

  @doc """
  Generate a list of jobs.
  """
  def list_jobs() do
    Jobs.list_jobs()
  end
end
