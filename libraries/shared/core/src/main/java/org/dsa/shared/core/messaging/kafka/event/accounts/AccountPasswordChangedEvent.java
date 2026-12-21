package org.dsa.shared.core.messaging.kafka.event.accounts;

import lombok.*;

@Data
@SuperBuilder
@NoArgsConstructor
@EqualsAndHashCode(callSuper = true)
@ToString(callSuper = true)
public class AccountPasswordChangedEvent extends AccountEvent {
}