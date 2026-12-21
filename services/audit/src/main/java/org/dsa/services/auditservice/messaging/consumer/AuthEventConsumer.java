package org.dsa.services.auditservice.messaging.consumer;

import lombok.RequiredArgsConstructor;
import org.dsa.services.auditservice.service.AuditService;
import org.dsa.shared.core.messaging.kafka.event.auth.AuthEvent;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

import static org.dsa.shared.core.messaging.kafka.contract.Topic.AUTHENTICATION_TOPIC;

@Component
@RequiredArgsConstructor
public class AuthEventConsumer {

  private final AuditService auditService;

  @KafkaListener(topics = AUTHENTICATION_TOPIC)
  public void consume(AuthEvent authEvent) {
    auditService.register(authEvent);
  }
}
