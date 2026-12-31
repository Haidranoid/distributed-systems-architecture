defmodule WorkhorseJobs.Jobs.JobStatuses do
  @moduledoc """
  Jobs statuses.  
  """
  @type t ::
          :scheduled
          | :queued
          | :started
          | :completed
          | :failed
          | :canceled
          | :stopped

  @statuses [
    :scheduled,
    :queued,
    :started,
    :completed,
    :failed,
    :canceled,
    :stopped
  ]

  @spec all() :: [t()]
  def all, do: @statuses

  for status <- @statuses do
    def unquote(status)(), do: unquote(status)
  end

  @doc """
  Validates if a `Job` status exists. 
  """
  @spec valid?(term()) :: boolean()
  def valid?(status), do: status in @statuses

  @doc """
  Casts a status string or a list of status strings into valid job status atoms.

  Any invalid or unrecognized values are ignored and filtered out.

  ## Examples

      iex> cast_status("started")
      [:started]

      iex> cast_status(["created", "invalid", "success"])
      [:created, :success]
      
      iex> cast_status(nil)
      []

  """
  @spec cast_status(String.t()) :: [t()]
  def cast_status(status) when is_binary(status), do: to_status(status)

  @spec cast_status([String.t()]) :: [t()]
  def cast_status(statuses) when is_list(statuses),
    do: Enum.flat_map(statuses, &cast_status/1)

  @spec cast_status(term()) :: [t()]
  def cast_status(_), do: []

  @spec to_status(String.t()) :: [t()]
  def to_status(status) when is_binary(status) do
    case Enum.find(all(), &(Atom.to_string(&1) == status)) do
      nil -> []
      valid_status -> [valid_status]
    end
  end

  # @doc """
  # Returns a map of valid job statuses for dot-access.
  #
  # ## Examples
  #
  #     iex> Jobs.statuses().completed
  #     :completed
  #
  #     iex> Jobs.statuses().failed
  #     :failed
  #
  # """
  # @spec statuses() :: %{required(t()) => t()}
  # def statuses, do: Map.new(all(), &{&1, &1})
end
