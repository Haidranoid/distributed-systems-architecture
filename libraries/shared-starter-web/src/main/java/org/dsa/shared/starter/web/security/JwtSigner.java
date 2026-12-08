package org.dsa.shared.starter.web.security;

import io.jsonwebtoken.Jwts;
import lombok.Data;
import lombok.RequiredArgsConstructor;

import java.security.PrivateKey;
import java.util.Date;
import java.util.List;
import java.util.Map;

@Data
@RequiredArgsConstructor
public class JwtSigner {

  private final PrivateKey privateKey;
  private final String issuer;
  private final List<String> audience;
  private final Long accessTokenExpiration;
  private final Long refreshTokenExpiration;

  public String buildAccessToken(String userId, Map<String, Object> claims) throws Exception {
    return buildToken(userId, claims, accessTokenExpiration);
  }

  public String buildRefreshToken(String userId) throws Exception {
    return buildToken(userId, Map.of(), refreshTokenExpiration);
  }

  private String buildToken(String userId, Map<String, Object> claims, Long exp) throws Exception {
    return Jwts.builder()
        .signWith(privateKey)
        .issuer(issuer)
        .subject(userId)
        .claims(claims)
        .issuedAt(new Date())
        .expiration(new Date(System.currentTimeMillis() + exp))
        .audience()
        .add(audience)
        .and()
        .compact();
  }
}
