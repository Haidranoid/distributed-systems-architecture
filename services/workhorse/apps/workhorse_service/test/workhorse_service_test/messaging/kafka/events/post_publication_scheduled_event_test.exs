defmodule WorkhorseServiceTest.Messaging.Kafka.Events.PostPublicationScheduledEventTest do
  use ExUnit.Case, async: true
  use WorkhorseService.Utils, :messaging

  alias WorkhorseService.Messaging.Kafka.Contracts.EventEnvelope
  alias WorkhorseService.Messaging.Kafka.Events.PostPublicationScheduledEvent

  describe "PostPublicationScheduledEvent" do
    test "deserializes a post publication scheduled event" do
      # path =
      #   Path.join([
      #     Application.fetch_env!(@config_app, :static_dir_path),
      #     "post-publication-scheduled-event.json"
      #   ])
      path = Path.join(get_static_dir(), "post-publication-scheduled-event.json")

      json = File.read!(path)

      assert {:ok, map} = Jason.decode(json)

      assert {:ok, %EventEnvelope{} = event} = EventEnvelope.from_json_map(map)

      assert {:ok, %PostPublicationScheduledEvent{} = payload} =
               PostPublicationScheduledEvent.from_envelope(event)

      assert event.event_id == "019b7f3a-8c21-7d45-a912-123456789abc"
      assert event.event_type == "PostPublicationScheduledEvent"
      assert event.occurred_at == "2026-12-18T20:00:00Z"
      assert payload.post_id == 12_345
      assert payload.scheduled_at == "2026-12-20T15:00:00Z"
    end
  end
end
