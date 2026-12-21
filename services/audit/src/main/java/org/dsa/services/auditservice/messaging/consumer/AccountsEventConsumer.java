package org.dsa.services.auditservice.messaging.consumer;

import lombok.RequiredArgsConstructor;
import org.dsa.services.auditservice.service.AuditService;
import org.dsa.shared.core.messaging.kafka.event.accounts.AccountEvent;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

import static org.dsa.shared.core.messaging.kafka.contract.Topic.ACCOUNTS_TOPIC;

@Component
@RequiredArgsConstructor
public class AccountsEventConsumer {

  private final AuditService auditService;

  @KafkaListener(topics = ACCOUNTS_TOPIC)
  public void consume(AccountEvent accountEvent) {
    auditService.register(accountEvent);
  }
}
