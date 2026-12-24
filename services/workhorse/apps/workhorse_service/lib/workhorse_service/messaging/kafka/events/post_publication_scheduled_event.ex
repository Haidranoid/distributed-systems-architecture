defmodule WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent do
  alias WorkhorseService.Contracts.Messaging.Kafka.Events.EventEnvelope

  @behaviour WorkhorseService.Contracts.Messaging.Kafka.Events.EventBehavior

  @enforce_keys [:post_id, :scheduled_at]
  defstruct [
    :post_id,
    :scheduled_at
  ]

  @type t :: %__MODULE__{
          post_id: integer(),
          scheduled_at: String.t()
        }

  @impl true
  def from_envelope(%EventEnvelope{payload: payload}) do
    event_payload = %__MODULE__{
      post_id: payload["postId"],
      scheduled_at: payload["scheduledAt"]
    }

    {:ok, event_payload}
  end
end
