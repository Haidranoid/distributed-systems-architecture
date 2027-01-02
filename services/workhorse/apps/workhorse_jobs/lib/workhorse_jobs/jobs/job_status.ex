defmodule WorkhorseJobs.Jobs.JobStatus do
  @moduledoc false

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

  # for status <- @statuses do
  #   def unquote(status)(), do: unquote(status)
  # end

  @doc """
  Checks whether a `JobStatus` or list of status is valid.
  """
  @spec valid?(atom() | term()) :: boolean()
  def valid?(status) when is_atom(status), do: status in @statuses

  def valid?(_), do: false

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
  @spec cast([String.t() | [String.t()] | term()]) :: [t()]
  def cast(string_status) when is_binary(string_status) do
    case Enum.find(@statuses, &(Atom.to_string(&1) == string_status)) do
      nil -> []
      valid_status -> [valid_status]
    end
  end

  def cast(list_status) when is_list(list_status) do
    Enum.flat_map(list_status, &cast/1)
  end

  def cast(_), do: []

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
