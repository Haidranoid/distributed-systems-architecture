defmodule WorkhorseDomain.Jobs do
  @moduledoc """
  The WorkhorseDomain.Jobs context.
  """

  alias WorkhorseDomain.Jobs.Statuses
  alias WorkhorseDomain.Jobs.Transitions

  #########################################################
  ### Statuses
  #########################################################

  @doc """
  Validates if a `Job` status exists. 
  """
  @spec valid_status?(term()) :: boolean()
  def valid_status?(status), do: status in Statuses.all()

  @doc """
  Returns a map of valid job statuses for dot-access.

  ## Examples

      iex> Jobs.statuses().completed
      :completed

      iex> Jobs.statuses().failed
      :failed

  """
  @spec statuses() :: %{required(Statuses.t()) => Statuses.t()}
  def statuses, do: Map.new(Statuses.all(), &{&1, &1})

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
  @spec cast_status(String.t()) :: [Statuses.t()]
  def cast_status(status) when is_binary(status), do: to_status(status)

  @spec cast_status([String.t()]) :: [Statuses.t()]
  def cast_status(statuses) when is_list(statuses),
    do: Enum.flat_map(statuses, &cast_status/1)

  @spec cast_status(term()) :: [Statuses.t()]
  def cast_status(_), do: []

  @spec to_status(String.t()) :: [Statuses.t()]
  def to_status(status) when is_binary(status) do
    case Enum.find(Statuses.all(), &(Atom.to_string(&1) == status)) do
      nil -> []
      valid_status -> [valid_status]
    end
  end

  #########################################################
  ### Transitions
  #########################################################
  @spec transitions_from(term()) :: [Statuses.t()]
  def transitions_from(status), do: Map.get(Transitions.all(), status, [])

  @spec can_transition?(term(), term()) :: boolean()
  def can_transition?(current, target) do
    valid_status?(current) and Enum.member?(transitions_from(current), target)
  end
end
