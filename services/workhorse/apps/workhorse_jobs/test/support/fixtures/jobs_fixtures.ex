defmodule WorkhorseJobs.JobsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `WorkhorseJobs.Jobs` context.
  """

  alias WorkhorseJobs.Jobs

  def generate_scheduled_job(attrs \\ %{}) do
    default_attrs = %{
      task: "publish_post",
      scheduled_at: generate_utc_datetime(),
      payload: %{
        post_id: 123,
        scheduled_at: generate_utc_datetime()
      }
    }

    attrs = Map.merge(default_attrs, attrs)

    {:ok, job} =
      attrs
      |> Jobs.create_job()

    job
  end

  def generate_queued_job(attrs \\ %{}) do
    {:ok, job} =
      generate_scheduled_job(attrs)
      |> Jobs.queue_job()

    job
  end

  def generate_started_job(attrs \\ %{}) do
    {:ok, job} =
      generate_queued_job(attrs)
      |> Jobs.start_job()

    job
  end

  def generate_completed_job(attrs \\ %{}) do
    {:ok, job} =
      generate_started_job(attrs)
      |> Jobs.complete_job()

    job
  end

  def generate_failed_job(attrs \\ %{}) do
    {:ok, job} =
      generate_started_job(attrs)
      |> Jobs.fail_job()

    job
  end

  def generate_canceled_job(attrs \\ %{}) do
    {:ok, job} =
      generate_scheduled_job(attrs)
      |> Jobs.cancel_job()

    job
  end

  def generate_stopped_job(attrs \\ %{}) do
    {:ok, job} =
      generate_started_job(attrs)
      |> Jobs.stop_job()

    job
  end

  def generate_utc_datetime(amount \\ 1, unit \\ :day) do
    utc_date =
      DateTime.utc_now()
      |> DateTime.add(amount, unit)
      |> DateTime.truncate(:second)

    utc_date
  end

  def utc_datetime?(value) do
    match?(%DateTime{time_zone: "Etc/UTC"}, value)
  end
end
