defmodule WorkhorseService.Messaging.Kafka.Contracts.Topics do
  @moduledoc false

  @type t :: :accounts_topic | :authentication_topic | :posts_topic

  @topics [:accounts_topic, :authentication_topic, :posts_topic]

  for topic <- @topics do
    topic_as_string = Atom.to_string(topic)
    def unquote(topic)(), do: unquote(topic_as_string)
  end
end
