defprotocol KafkaEvent do
  @doc "Converts a  map to a event tuple"
  @spec from_map(map()) :: {:ok, map()} | {:error, term()}
  def from_map(map)
end

defimpl KafkaEvent, for: Map do
  def from_map(map) do
    kafka_event = %{
      event_id: map["eventId"],
      event_type: map["eventType"],
      occurred_at: map["occurredAt"]
    }

    {:ok, kafka_event}
  end
end

  # Inline implementation automatically targets %PostPublicationScheduledEvent{}
  # defimpl KafkaEvent do
  #   def from_map(map) do
  #     event = %__MODULE__{
  #       event_id: map["eventId"],
  #       event_type: map["eventType"],
  #       occurred_at: map["occurredAt"],
  #       post_id: map["postId"],
  #       scheduled_at: map["scheduledAt"]
  #     }
  #
  #     {:ok, event}
  #   end
  # end

