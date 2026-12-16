defmodule WorkhorseServiceJobs.JobsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `WorkhorseServiceJobs.Jobs` context.
  """

  alias WorkhorseServiceJobs.Jobs

  @doc """
  Generate a job.
  """
  def job_fixture(attrs \\ %{name: "Generate report"}) do
    {:ok, job} =
      attrs
      |> Jobs.create_job()

    job
  end

  @doc """
  Generates a UTC date to be used in a job.
  """
  def utc_date_fixture(amount \\ 1, unit \\ :day) do
    utc_date =
      DateTime.utc_now()
      |> DateTime.add(amount, unit)
      |> DateTime.truncate(:second)

    utc_date
  end
end
