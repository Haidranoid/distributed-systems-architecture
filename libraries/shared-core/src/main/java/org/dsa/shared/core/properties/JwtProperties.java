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
    String privateKey,
    String publicKey,
    List<String> audience) {
}
