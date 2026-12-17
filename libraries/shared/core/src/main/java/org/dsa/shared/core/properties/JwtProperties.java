package org.dsa.shared.core.properties;

import org.springframework.boot.context.properties.ConfigurationProperties;

import java.util.List;

// TODO: move to shared-security-starter
@ConfigurationProperties(prefix = "application.security.jwt")
public record JwtProperties(
    String issuer,
    String algorithm,
    Long accessTokenExpiration,
    Long refreshTokenExpiration,
    Signing signing,
    Verification verification,
    List<String> audience
) {
  public record Signing(String privateKey) {
  }

  public record Verification(String publicKey) {
  }
}


