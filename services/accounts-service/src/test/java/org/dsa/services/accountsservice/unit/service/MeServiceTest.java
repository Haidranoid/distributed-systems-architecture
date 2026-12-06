package org.dsa.services.accountsservice.unit.service;

import org.dsa.services.accountsservice.fixture.AccountDtoFixtures;
import org.dsa.services.accountsservice.fixture.AccountFixtures;
import org.dsa.services.accountsservice.mapper.AccountMapper;
import org.dsa.services.accountsservice.repository.AccountRepository;
import org.dsa.services.accountsservice.service.MeService;
import org.dsa.shared.core.exception.AccountNotFoundException;
import org.dsa.shared.core.exception.UnauthorizedException;
import org.dsa.shared.core.contracts.Roles;
import org.dsa.shared.starter.web.utils.CurrentSession;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
public class MeServiceTest {

  @Mock
  private AccountRepository accountRepository;
  @Mock
  private AccountMapper accountsMapper;
  @Mock
  private CurrentSession currentSession;

  @InjectMocks
  private MeService meService;

  @Test
  void me_whenThereIsASession_shouldReturnAuthAccountDto() {
    var username = "ronald";
    var currentSessionDto = AccountDtoFixtures.currentSessionDto(1L);
    var currentSessionAccount = AccountFixtures.currentSessionAccount(1L);

    when(currentSession.getCurrentUsername()).thenReturn(username);
    when(accountRepository.findByUsername(username)).thenReturn(Optional.of(currentSessionAccount));
    when(accountsMapper.mapToAccountResponse(currentSessionAccount)).thenReturn(currentSessionDto);

    var session = meService.me();

    assertNotNull(session);
    assertEquals(1L, session.id());
    assertEquals("ronald", session.username());
    assertEquals("ronald@email.com", session.email());
    assertEquals(Roles.USER, session.roles());
  }

  @Test
  void me_whenThereIsNotASession_shouldThrowException() {
    when(currentSession.getCurrentUsername()).thenReturn(null);

    var exception = assertThrows(UnauthorizedException.class, () -> meService.me());

    assertEquals(UnauthorizedException.class, exception.getClass());
  }

  @Test
  void me_whenThereIsASessionButIsNotFoundInDB_shouldThrowException() {
    var username = "ronald";

    when(currentSession.getCurrentUsername()).thenReturn(username);
    when(accountRepository.findByUsername(username)).thenReturn(Optional.empty());

    var exception = assertThrows(AccountNotFoundException.class, () -> meService.me());

    assertEquals(AccountNotFoundException.class, exception.getClass());
  }
}
