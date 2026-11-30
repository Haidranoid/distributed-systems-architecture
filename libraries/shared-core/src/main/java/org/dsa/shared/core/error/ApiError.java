package org.dsa.shared.core.error;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class ApiError {
  private final String message;
  private final LocalDateTime timestamp;
}
