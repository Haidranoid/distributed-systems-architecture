defmodule WorkhorseService.Messaging.Kafka.Contracts.EventEnvelope do
  @moduledoc false

  @enforce_keys [:event_id, :event_type, :occurred_at, :payload]

  defstruct [
    :event_id,
    :event_type,
    :occurred_at,
    :payload
  ]

  @type t :: %__MODULE__{
          event_id: String.t(),
          event_type: String.t(),
          occurred_at: String.t(),
          payload: map()
        }

  def from_json_map(json_map) do
    event_envelope = %__MODULE__{
      event_id: json_map["eventId"],
      event_type: json_map["eventType"],
      occurred_at: json_map["occurredAt"],
      payload: json_map["payload"]
    }

    {:ok, event_envelope}
  end
end
