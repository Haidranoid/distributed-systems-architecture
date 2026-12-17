package org.dsa.services.accountsservice.unit.mapper;

import org.dsa.services.accountsservice.dto.request.CreateAccountRequest;
import org.dsa.services.accountsservice.dto.response.AccountResponse;
import org.dsa.services.accountsservice.entity.Account;
import org.dsa.services.accountsservice.fixture.AccountDtoFixtures;
import org.dsa.services.accountsservice.fixture.AccountFixtures;
import org.dsa.services.accountsservice.mapper.AccountMapper;
import org.dsa.shared.core.contracts.Roles;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

public class AccountMapperTest {

  private final AccountMapper mapper = new AccountMapper();

  @Test
  void mapCreateAccountRequestToEntity_shouldMapAllFields() {
    CreateAccountRequest createAccountRequest = AccountDtoFixtures.createAdminAccountDto();

    Account account = mapper.mapCreateAccountRequestToEntity(createAccountRequest);

    assertThat(account.getUsername()).isEqualTo("admin");
    assertThat(account.getFirstName()).isEqualTo("Steve");
    assertThat(account.getLastName()).isEqualTo("Rogers");
    assertThat(account.getEmail()).isEqualTo("admin@email.com");
    assertThat(account.getPassword()).isEqualTo("<PASSWORD>");
    assertThat(account.getRoles()).isEqualTo(Roles.ADMIN);
  }

  @Test
  void mapToAccountResponse_shouldMapAllFields() {
    Account account = AccountFixtures.adminAccountPersisted(1L);

    AccountResponse dto = mapper.mapToAccountResponse(account);

    assertThat(dto.id()).isEqualTo(1L);
    assertThat(dto.username()).isEqualTo("admin");
    assertThat(dto.firstName()).isEqualTo("Steve");
    assertThat(dto.lastName()).isEqualTo("Rogers");
    assertThat(dto.email()).isEqualTo("admin@email.com");
    assertThat(dto.roles()).isEqualTo(Roles.ADMIN);
  }
}
