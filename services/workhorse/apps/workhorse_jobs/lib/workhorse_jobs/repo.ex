defmodule WorkhorseJobs.Repo do
  use Ecto.Repo,
    otp_app: :workhorse_jobs,
    adapter: Ecto.Adapters.Postgres
end
