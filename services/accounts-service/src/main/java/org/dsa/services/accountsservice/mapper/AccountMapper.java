package org.dsa.services.accountsservice.mapper;

import org.dsa.services.accountsservice.dto.request.CreateAccountRequest;
import org.dsa.services.accountsservice.dto.response.AccountResponse;
import org.dsa.services.accountsservice.entity.Account;
import org.springframework.stereotype.Component;

@Component
public class AccountMapper {

  public Account mapCreateAccountRequestToEntity(CreateAccountRequest dto) {
    return Account.builder()
        .username(dto.username())
        .firstName(dto.firstName())
        .lastName(dto.lastName())
        .email(dto.email())
        .password(dto.password())
        .roles(dto.roles())
        .build();
  }

  public AccountResponse mapToAccountResponse(Account account) {
    return AccountResponse.builder()
        .id(account.getId())
        .username(account.getUsername())
        .firstName(account.getFirstName())
        .lastName(account.getLastName())
        .email(account.getEmail())
        .roles(account.getRoles())
        .build();
  }
}
