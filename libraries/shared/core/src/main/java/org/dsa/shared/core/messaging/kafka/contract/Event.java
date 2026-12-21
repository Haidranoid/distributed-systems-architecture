package org.dsa.shared.core.messaging.kafka.contract;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.SuperBuilder;

import java.time.Instant;
import java.util.UUID;

@Data
@SuperBuilder
@NoArgsConstructor
public class Event {
  private UUID eventId;
  private Instant occurredAt;
}
