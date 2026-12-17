defmodule WorkhorseServiceJobs.JobsBehavior do
  alias WorkhorseServiceJobs.Jobs.Job

  @callback list_jobs() :: [Job.t()]
  @callback get_job!(term()) :: Job.t() | Ecto.NoResultsError
end
