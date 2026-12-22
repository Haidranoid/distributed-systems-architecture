defmodule WorkhorseServiceTest.Messaging.Kafka.Consumers.PostsEventConsumerTest do
  use WorkhorseJobs.DataCase, async: false

  alias Broadway.Message
  alias WorkhorseJobs.Jobs
  alias WorkhorseService.Messaging.Kafka.Consumers.PostsEventConsumer

  describe "PostsEventConsumer" do
    test "creates and schedules a job from a post publication event" do
      scheduled_at =
        DateTime.utc_now()
        |> DateTime.add(3600, :second)
        |> DateTime.truncate(:second)
        |> DateTime.to_iso8601()

      json_event = """
      {
        "eventId": "#{Ecto.UUID.generate()}",
        "eventType": "PostPublicationScheduledEvent",
        "occurredAt": "2026-12-21T20:00:00Z",
        "payload": {
          "postId": 12345,
          "scheduledAt": "#{scheduled_at}"
        }
      }
      """

      message = %Message{
        data: json_event,
        acknowledger: {Broadway.NoopAcknowledger, nil, nil}
      }

      result = PostsEventConsumer.handle_message(:default, message, %{})

      assert %Message{} = result

      [job] = Jobs.list_jobs()

      assert job.event_id != nil
      assert job.task == "publish_post"
      assert job.payload == %{"post_id" => 12345}
      assert job.status == :scheduled
      assert %DateTime{} = job.scheduled_at
    end
  end
end
