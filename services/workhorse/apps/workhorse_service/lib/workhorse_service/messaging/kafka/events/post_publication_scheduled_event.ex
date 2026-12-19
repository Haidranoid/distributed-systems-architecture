defmodule WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent do
  @enforce_keys [:event_id, :occurred_at, :post_id, :scheduled_at]

  defstruct [
    :event_id,
    :occurred_at,
    :post_id,
    :scheduled_at
  ]

  @type t :: %__MODULE__{
          event_id: String.t(),
          occurred_at: String.t(),
          post_id: integer(),
          scheduled_at: String.t()
        }
end
