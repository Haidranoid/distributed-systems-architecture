defmodule WorkhorseServiceJobs.Jobs.ChangesetValidations do
  import Ecto.Changeset

  @spec validate_future_date(Ecto.Changeset.t(), atom()) :: Ecto.Changeset.t()
  def validate_future_date(changeset, field) do
    validate_change(changeset, field, fn _field, datetime ->
      case DateTime.compare(datetime, DateTime.utc_now()) do
        :gt -> []
        _ -> [{field, "must be a future date"}]
      end
    end)
  end
end
