package org.dsa.services.accountsservice.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.dsa.services.accountsservice.dto.response.AccountResponse;
import org.dsa.services.accountsservice.mapper.AccountMapper;
import org.dsa.services.accountsservice.repository.AccountRepository;
import org.dsa.shared.core.exception.AccountNotFoundException;
import org.dsa.shared.core.exception.UnauthorizedException;
import org.dsa.shared.starter.web.utils.CurrentSession;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Slf4j
@Service
@Transactional
@RequiredArgsConstructor
public class MeService {

  private final AccountRepository accountRepository;
  private final AccountMapper accountMapper;
  private final CurrentSession currentSession;

  public AccountResponse me() {
    var username = currentSession.getCurrentUsername();

    if (username == null) {
      throw new UnauthorizedException();
    }

    var account =
        accountRepository
            .findByUsername(username)
            .orElseThrow(() -> new AccountNotFoundException("username " + username));

    return accountMapper.mapToAccountResponse(account);
  }
}
