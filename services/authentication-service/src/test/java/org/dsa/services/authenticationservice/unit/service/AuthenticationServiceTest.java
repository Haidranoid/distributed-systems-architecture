package org.dsa.services.authenticationservice.unit.service;

import org.dsa.services.authenticationservice.constant.TokenType;
import org.dsa.services.authenticationservice.dto.response.AccountResponse;
import org.dsa.services.authenticationservice.fixture.AuthenticationDtoFixtures;
import org.dsa.services.authenticationservice.mapper.AuthenticationMapper;
import org.dsa.services.authenticationservice.messaging.producer.AuthEventProducer;
import org.dsa.services.authenticationservice.properties.Endpoints;
import org.dsa.services.authenticationservice.repository.TokenRepository;
import org.dsa.services.authenticationservice.service.AuthenticationService;
import org.dsa.services.authenticationservice.service.JwtSignerService;
import org.dsa.shared.core.contracts.Permission;
import org.dsa.shared.core.exception.InvalidCredentialsException;
import org.dsa.shared.core.messaging.events.UserLoggedInEvent;
import org.dsa.shared.core.messaging.events.UserSignedUpEvent;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Mockito;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.server.ResponseStatusException;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AuthenticationServiceTest {

  @Mock
  private JwtSignerService jwtSignerService;
  @Mock
  private RestTemplate restTemplate;
  @Mock
  private Endpoints endpoints;
  @Mock
  private TokenRepository tokenRepository;
  @Mock
  private AuthenticationMapper authMapper;
  //@Mock
  //private AuthEventProducer authEventProducer;

  @InjectMocks
  private AuthenticationService authenticationService;

  @Test
  void login_whenCredentialsAreValid_shouldReturnAuthResponseDto() {
    var loginDto = AuthenticationDtoFixtures.loginWithUsernameAndPassword();
    var accountAuthenticated = AuthenticationDtoFixtures.loginAuthAccountDto(1L);
    var accessToken = AuthenticationDtoFixtures.randomAccessToken();
    var refreshToken = AuthenticationDtoFixtures.randomRefreshToken();
    var authResponseDto = AuthenticationDtoFixtures.loginAuthResponseDto(1L);

    var roles = List.of(accountAuthenticated.roles().name());
    var scopes =
        accountAuthenticated.roles().getPermissions().stream()
            .map(Permission::getPermission)
            .toList();

    Map<String, Object> claims = new HashMap<>();
    claims.put("roles", roles);
    claims.put("scope", String.join(" ", scopes));

    when(restTemplate.postForObject(
        endpoints.accountsServiceInternalEndpoint() + "/verify-credentials",
        loginDto,
        AccountResponse.class))
        .thenReturn(accountAuthenticated);

    when(jwtSignerService.generateAccessToken(String.valueOf(accountAuthenticated.id()), claims))
        .thenReturn(accessToken);

    when(jwtSignerService.generateRefreshToken(String.valueOf(accountAuthenticated.id())))
        .thenReturn(refreshToken);

    when(authMapper.mapToAuthResponseDto(accountAuthenticated, accessToken, refreshToken))
        .thenReturn(authResponseDto);

    /*
    Mockito.doNothing()
        .when(authEventProducer)
        .publish(
            UserLoggedInEvent.builder()
                .accountId(accountAuthenticated.id())
                .username(accountAuthenticated.username())
                .email(accountAuthenticated.email())
                .build());
    */
    var session = authenticationService.login(loginDto);

    assertEquals(accessToken, session.accessToken());
    assertEquals(refreshToken, session.refreshToken());
    assertEquals(loginDto.username(), session.accountResponse().username());
  }

  @Test
  void login_whenCredentialsAreInvalid_shouldThrowException() {
    var loginDto = AuthenticationDtoFixtures.loginWithUsernameAndPassword();

    when(restTemplate.postForObject(
        endpoints.accountsServiceInternalEndpoint() + "/verify-credentials",
        loginDto,
        AccountResponse.class))
        .thenThrow(
            new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid username or password"));

    var exception =
        assertThrows(ResponseStatusException.class, () -> authenticationService.login(loginDto));

    assertEquals("400 BAD_REQUEST \"Invalid username or password\"", exception.getMessage());
  }

  @Test
  void login_whenAuthenticationReturnsNullValue_shouldThrowException() {
    var loginDto = AuthenticationDtoFixtures.loginWithUsernameAndPassword();

    when(restTemplate.postForObject(
        endpoints.accountsServiceInternalEndpoint() + "/verify-credentials",
        loginDto,
        AccountResponse.class))
        .thenReturn(null);

    var exception =
        assertThrows(
            InvalidCredentialsException.class, () -> authenticationService.login(loginDto));

    assertEquals("Invalid credentials", exception.getMessage());
  }

  @Test
  void signup_whenUserIsNotDuplicated_shouldReturnAuthResponseDto() {
    var signupDto = AuthenticationDtoFixtures.managerSignupDto();
    var accountCreated = AuthenticationDtoFixtures.signupAuthAccountDto(1L);
    var accessToken = AuthenticationDtoFixtures.randomAccessToken();
    var refreshToken = AuthenticationDtoFixtures.randomRefreshToken();
    var authResponseDto = AuthenticationDtoFixtures.signupAuthResponseDto(1L);

    when(restTemplate.postForObject(
        endpoints.accountsServiceInternalEndpoint(), signupDto, AccountResponse.class))
        .thenReturn(accountCreated);

    when(jwtSignerService.generateAccessToken(accountCreated.username(), new HashMap<>()))
        .thenReturn(accessToken);

    when(jwtSignerService.generateRefreshToken(accountCreated.username())).thenReturn(refreshToken);

    when(authMapper.mapToAuthResponseDto(accountCreated, accessToken, refreshToken))
        .thenReturn(authResponseDto);

    // TODO: verify method params
    /*
    Mockito.doNothing()
        .when(authEventProducer)
        .publish(
            UserSignedUpEvent.builder()
                .accountId(accountCreated.id())
                .username(accountCreated.username())
                .email(accountCreated.email())
                .build());
    */
    var authResponse = authenticationService.signup(signupDto);

    assertEquals(accessToken, authResponse.accessToken());
    assertEquals(refreshToken, authResponse.refreshToken());
    assertEquals(signupDto.username(), authResponse.accountResponse().username());
  }

  @Test
  void signup_whenUserIsNotDuplicated_shouldSaveAccountToken() {
    var signupDto = AuthenticationDtoFixtures.managerSignupDto();
    var accountCreated = AuthenticationDtoFixtures.signupAuthAccountDto(1L);
    var accessToken = AuthenticationDtoFixtures.randomAccessToken();
    var refreshToken = AuthenticationDtoFixtures.randomRefreshToken();
    var authResponseDto = AuthenticationDtoFixtures.signupAuthResponseDto(1L);

    when(restTemplate.postForObject(
        endpoints.accountsServiceInternalEndpoint(), signupDto, AccountResponse.class))
        .thenReturn(accountCreated);

    when(jwtSignerService.generateAccessToken(accountCreated.username(), new HashMap<>()))
        .thenReturn(accessToken);

    when(jwtSignerService.generateRefreshToken(accountCreated.username())).thenReturn(refreshToken);

    when(authMapper.mapToAuthResponseDto(accountCreated, accessToken, refreshToken))
        .thenReturn(authResponseDto);

    // TODO: verify method params
    /*
    Mockito.doNothing()
        .when(authEventProducer)
        .publish(
            UserSignedUpEvent.builder()
                .accountId(accountCreated.id())
                .username(accountCreated.username())
                .email(accountCreated.email())
                .build());
    */
    authenticationService.signup(signupDto);

    verify(tokenRepository)
        .save(
            argThat(
                tokenEntity ->
                    tokenEntity.getAccountId().equals(accountCreated.id())
                        && tokenEntity.getToken().equals(accessToken)
                        && tokenEntity.getTokenType().equals(TokenType.BEARER)
                        && !tokenEntity.isExpired()
                        && !tokenEntity.isRevoked()));
  }

  @Test
  void signup_whenUserIsDuplicated_shouldThrowException() {
    var signupDto = AuthenticationDtoFixtures.managerSignupDto();

    when(restTemplate.postForObject(
        endpoints.accountsServiceInternalEndpoint(), signupDto, AccountResponse.class))
        .thenThrow(new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid request body"));

    var exception =
        assertThrows(ResponseStatusException.class, () -> authenticationService.signup(signupDto));

    assertEquals("400 BAD_REQUEST \"Invalid request body\"", exception.getMessage());
  }

  @Test
  void signup_whenAccountVerificationReturnsNullValue_shouldThrowException() {
    var signupDto = AuthenticationDtoFixtures.managerSignupDto();

    when(restTemplate.postForObject(
        endpoints.accountsServiceInternalEndpoint(), signupDto, AccountResponse.class))
        .thenReturn(null);

    var exception =
        assertThrows(ResponseStatusException.class, () -> authenticationService.signup(signupDto));

    assertEquals("400 BAD_REQUEST \"Invalid request body\"", exception.getMessage());
  }

  /*
  @Test
  void refreshToken_whenRefreshTokenIsValid_shouldReturnAuthResponseDto() {
      //TODO
  }

  @Test
  void refreshToken_whenRefreshTokenIsValid_shouldRevokePreviousTokens() {
      //TODO
  }

  @Test
  void refreshToken_whenRefreshTokenIsExpired_shouldDoNothing() {
      //TODO
  }
  */
}
