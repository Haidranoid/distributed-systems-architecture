defmodule WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent do
  @behaviour WorkhorseService.Messaging.Kafka.Contracts.EventBehavior

  @enforce_keys [:event_id, :event_type, :occurred_at, :post_id, :scheduled_at]

  defstruct [
    :event_id,
    :event_type,
    :occurred_at,
    :post_id,
    :scheduled_at
  ]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: String.t(),
          post_id: integer(),
          scheduled_at: String.t()
        }

  @impl true
  def from_map(map) do
    event = %__MODULE__{
      event_id: map["eventId"],
      event_type: map["eventType"],
      occurred_at: map["occurredAt"],
      post_id: map["postId"],
      scheduled_at: map["scheduledAt"]
    }

    {:ok, event}
  end
end
