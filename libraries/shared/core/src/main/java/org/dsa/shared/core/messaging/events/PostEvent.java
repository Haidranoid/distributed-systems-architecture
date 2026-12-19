package org.dsa.shared.core.messaging.events;

import org.dsa.shared.core.messaging.contracts.KafkaEvent;

public interface PostEvent extends KafkaEvent {
  Long postId();
}
