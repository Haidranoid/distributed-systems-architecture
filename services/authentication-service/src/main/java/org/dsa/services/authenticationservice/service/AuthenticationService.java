package org.dsa.services.authenticationservice.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dsa.services.authenticationservice.constant.TokenType;
import org.dsa.services.authenticationservice.dto.request.LoginRequest;
import org.dsa.services.authenticationservice.dto.request.SignupRequest;
import org.dsa.services.authenticationservice.dto.response.AccountResponse;
import org.dsa.services.authenticationservice.dto.response.AuthenticationResponse;
import org.dsa.services.authenticationservice.entity.Token;
import org.dsa.services.authenticationservice.mapper.AuthenticationMapper;
import org.dsa.services.authenticationservice.properties.Endpoints;
import org.dsa.services.authenticationservice.repository.TokenRepository;
import org.dsa.shared.core.contracts.Permission;
import org.dsa.shared.core.exception.InvalidCredentialsException;
import org.dsa.shared.starter.web.security.JwtSigner;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.server.ResponseStatusException;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

//import org.dsa.services.authenticationservice.messaging.producer.AuthEventProducer;

@Slf4j
@Service
@Transactional
@RequiredArgsConstructor
public class AuthenticationService {

  private final JwtSigner jwtSigner;
  private final RestTemplate restTemplate;
  private final Endpoints endpoints;
  private final TokenRepository tokenRepository;
  private final AuthenticationMapper authMapper;
  //private final AuthEventProducer authEventProducer;

  public AuthenticationResponse login(LoginRequest loginRequest) throws Exception {
    var accountAuthenticated =
        restTemplate.postForObject(
            endpoints.accountsServiceInternalEndpoint() + "/verify-credentials",
            loginRequest,
            AccountResponse.class);

    if (accountAuthenticated == null) {
      throw new InvalidCredentialsException();
    }

    var roles = List.of(accountAuthenticated.roles().name());

    var scopes =
        accountAuthenticated.roles().getPermissions().stream()
            .map(Permission::getPermission)
            .toList();

    Map<String, Object> claims = new HashMap<>();
    claims.put("roles", roles);
    claims.put("scope", String.join(" ", scopes));

    var accessToken = jwtSigner.buildAccessToken(accountAuthenticated.id().toString(), claims);
    var refreshToken = jwtSigner.buildRefreshToken(accountAuthenticated.id().toString());

    var authResponseDto = authMapper.mapToAuthResponseDto(accountAuthenticated, accessToken, refreshToken);

    /*
    authEventProducer.publish(
        UserLoggedInEvent.builder()
            .accountId(accountAuthenticated.id())
            .username(accountAuthenticated.username())
            .email(accountAuthenticated.email())
            .build());
    */
    return authResponseDto;
  }

  public AuthenticationResponse signup(SignupRequest signupRequest) throws Exception {
    var accountCreated =
        restTemplate.postForObject(
            endpoints.accountsServiceInternalEndpoint(), signupRequest, AccountResponse.class);

    if (accountCreated == null) {
      throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid request body");
    }

    /*
    var roles = List.of();
    List<String> scopes = Collections.emptyList();

    Map<String, Object> claims = new HashMap<>();
    claims.put("roles", roles);
    claims.put("scope", String.join(" ", scopes));

    var accessToken = jwtSigner.buildAccessToken(accountCreated.id().toString(), claims);
    var refreshToken = jwtSigner.buildRefreshToken(accountCreated.id().toString(), Map.of());
  */
    var accessToken = jwtSigner.buildAccessToken(accountCreated.id().toString(), new HashMap<>());
    var refreshToken = jwtSigner.buildRefreshToken(accountCreated.id().toString());

    saveAccountToken(accountCreated.id(), accessToken);

    var authResponseDto = authMapper.mapToAuthResponseDto(accountCreated, accessToken, refreshToken);

    /*
    authEventProducer.publish(
        UserSignedUpEvent.builder()
            .accountId(accountCreated.id())
            .username(accountCreated.id().toString())
            .email(accountCreated.email())
            .build());
    */
    return authResponseDto;
  }

  /*

  public void refreshToken(HttpServletRequest request, HttpServletResponse response) throws IOException {

      final String authHeader = request.getHeader(HttpHeaders.AUTHORIZATION);
      if (authHeader == null || !authHeader.startsWith("Bearer ")) {
          return;
      }

      final String refreshToken = authHeader.split(" ")[1].trim();
      if (jwtService.isExpired(refreshToken)) {
          return;
      }

      final String username = jwtService.decode(refreshToken).getSubject();
      if (username == null) {
          return;
      }

      // var dbAccount = accountHttpClient.find(username);

      var account = restTemplate.getForObject(
              endpoints.accountServiceEndpoint() + "/" + username,
              AuthAccountDto.class
      );

      if (account == null) {
          return;
      }

      if (!(username.equals(account.username()))) {
          return;
      }

      var accessToken = jwtService.buildAccessToken(account.username());

      revokeAllAccountTokensById(account.id());
      saveAccountToken(account.id(), accessToken);

      var refreshTokenRequestResponse = AuthResponseDto.builder()
              .accessToken(accessToken)
              .refreshToken(refreshToken)
              .accountResponse(account)
              .build();

      new ObjectMapper().writeValue(response.getOutputStream(), refreshTokenRequestResponse);
  }

  */

  private void saveAccountToken(Long accountId, String jwtToken) {
    var token =
        Token.builder()
            .accountId(accountId)
            .token(jwtToken)
            .tokenType(TokenType.BEARER)
            .expired(false)
            .revoked(false)
            .build();

    tokenRepository.save(token);
  }

  /*
  private void revokeAllAccountTokensById(Long accountId) {
      var validUserTokens = tokenRepository.findAllValidTokensByAccountId(accountId);

      if (validUserTokens.isEmpty()) {
          return;
      }

      validUserTokens.forEach(token -> {
          token.setExpired(true);
          token.setRevoked(true);
      });

      tokenRepository.saveAll(validUserTokens);
  }

   */
}
