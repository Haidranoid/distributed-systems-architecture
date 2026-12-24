defmodule WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent do
  @moduledoc false

  alias WorkhorseService.Messaging.Kafka.Contracts.EventEnvelope

  @behaviour WorkhorseService.Messaging.Kafka.Contracts.KafkaEvent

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
