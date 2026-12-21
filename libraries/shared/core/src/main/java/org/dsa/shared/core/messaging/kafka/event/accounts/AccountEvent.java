package org.dsa.shared.core.messaging.kafka.event.accounts;

import lombok.*;
import org.dsa.shared.core.messaging.kafka.contract.Event;

@Data
@SuperBuilder
@NoArgsConstructor
@EqualsAndHashCode(callSuper = true)
@ToString(callSuper = true)
public class AccountEvent extends Event {
  private Long accountId;
}
