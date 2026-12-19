package org.dsa.services.auditservice.entity;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.NonNull;
import lombok.Setter;
import lombok.experimental.SuperBuilder;

@Table(name = "audit_events")
@Entity
@Getter
@Setter
@SuperBuilder
@NoArgsConstructor
public class AuditEvent {

  @Id @GeneratedValue private Long id;

  @NonNull
  @Column(nullable = false, updatable = false, unique = true)
  private UUID eventId;

  @NonNull
  @Column(nullable = false, updatable = false)
  private String eventType;

  @NonNull
  @Column(nullable = false, updatable = false)
  private Instant occurredAt;

  @NonNull
  @Column(nullable = false, updatable = false)
  // @JdbcTypeCode(SqlTypes.JSON)
  private String payload;
}
