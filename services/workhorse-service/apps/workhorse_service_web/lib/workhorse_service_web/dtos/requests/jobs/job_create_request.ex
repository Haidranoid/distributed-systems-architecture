defmodule WorkhorseServiceWeb.Dtos.Requests.Jobs.JobCreateRequest do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key false

  embedded_schema do
    field(:name, :string)
    field(:scheduled_at, :utc_datetime)
  end

  def changeset(request, attrs \\ %{}) do
    request
    |> cast(attrs, [:name, :scheduled_at])
    |> validate_required([:name])
    |> validate_length(:name, min: 3, max: 100)
  end
end
