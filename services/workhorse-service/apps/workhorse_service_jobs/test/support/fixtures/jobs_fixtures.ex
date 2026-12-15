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
  Generates the date to be used in a job.

  Uses the UTC format and the amount and unit passed are added/substracted relative to now
  """
  def create_utc_date(amount \\ 1, unit \\ :day) do
    utc_date =
      DateTime.utc_now()
      |> DateTime.add(amount, unit)
      |> DateTime.truncate(:second)

    utc_date
  end
end
