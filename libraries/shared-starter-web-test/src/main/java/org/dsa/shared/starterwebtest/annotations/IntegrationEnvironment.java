package org.dsa.shared.starterwebtest.annotations;

import java.lang.annotation.*;
import org.dsa.shared.starterwebtest.config.ContainersTestConfig;
import org.springframework.context.annotation.Import;
import org.springframework.test.context.ActiveProfiles;

@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@Inherited
@ActiveProfiles("it")
@Import(ContainersTestConfig.class)
public @interface IntegrationEnvironment {}
