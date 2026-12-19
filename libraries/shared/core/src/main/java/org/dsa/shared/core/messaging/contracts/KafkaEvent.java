package org.dsa.shared.core.messaging.contracts;

import java.time.Instant;
import java.util.UUID;

public interface KafkaEvent {
  UUID eventId();
  Instant occurredAt();
}
