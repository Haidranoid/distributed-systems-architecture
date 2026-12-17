# Ecto SQL Sandbox y ExUnit en proyectos Elixir

## 1. Contexto

Ecto SQL Sandbox permite ejecutar pruebas contra una base de datos real utilizando conexiones controladas y transacciones aisladas. Su objetivo es evitar que los datos creados durante una prueba contaminen otras pruebas.

Una configuración habitual en `test/test_helper.exs` es:

```elixir
ExUnit.start(max_cases: 4)

Ecto.Adapters.SQL.Sandbox.mode(
  WorkhorseServiceJobs.Repo,
  :manual
)
```

Estas dos configuraciones controlan aspectos diferentes:

- `ExUnit.start(max_cases: 4)` limita el número máximo de casos de prueba que ExUnit ejecuta concurrentemente.
- `Ecto.Adapters.SQL.Sandbox.mode(Repo, :manual)` configura el Sandbox para que los procesos de prueba deban adquirir explícitamente una conexión o recibir permiso para utilizarla.

`max_cases` no limita el tamaño del pool de Postgrex. El tamaño del pool se configura por separado mediante `pool_size` en la configuración del Repo.

---

## 2. Modos de funcionamiento de SQL Sandbox

El segundo argumento de `Ecto.Adapters.SQL.Sandbox.mode/2` determina cómo se administran las conexiones del Sandbox.

### 2.1. Modo `:auto`

```elixir
Ecto.Adapters.SQL.Sandbox.mode(Repo, :auto)
```

En este modo, el Sandbox administra automáticamente la asignación de conexiones cuando los procesos acceden al Repo.

Es una modalidad que puede resultar útil cuando se necesita que el acceso al Repo funcione sin realizar manualmente un `checkout/1`.

No debe confundirse con el patrón habitual de pruebas transaccionales aisladas, donde se controla explícitamente la propiedad de cada conexión.

### 2.2. Modo `:manual`

```elixir
Ecto.Adapters.SQL.Sandbox.mode(Repo, :manual)
```

En este modo, los procesos deben obtener explícitamente una conexión antes de ejecutar operaciones contra el Repo.

El mecanismo tradicional es `checkout/1`:

```elixir
setup do
  :ok = Ecto.Adapters.SQL.Sandbox.checkout(Repo)
end
```

El proceso que ejecuta el test obtiene la propiedad de una conexión. Las operaciones realizadas mediante esa conexión se ejecutan dentro de una transacción que el Sandbox revierte al finalizar el checkout.

Esto permite que las pruebas mantengan sus datos aislados.

El modo manual también permite controlar qué procesos secundarios pueden utilizar una conexión mediante mecanismos de ownership, como `allow/3`, o mediante una conexión compartida.

**Ventaja:** permite ejecutar pruebas concurrentes cuando cada prueba tiene su propia conexión y los procesos están correctamente autorizados.

### 2.3. Modo `{:shared, owner}`

```elixir
Ecto.Adapters.SQL.Sandbox.mode(
  Repo,
  {:shared, self()}
)
```

El modo compartido utiliza el PID indicado como propietario de la conexión. Otros procesos pueden utilizar esa conexión compartida sin tener que recibir permisos individualmente.

Un caso típico es cuando el test inicia un proceso secundario:

```elixir
test "creates a job asynchronously" do
  task =
    Task.async(fn ->
      Repo.insert!(%Job{name: "Example"})
    end)

  Task.await(task)
end
```

En modo manual, el proceso secundario normalmente no puede utilizar la conexión del proceso principal sin autorización.

Para utilizar el modo compartido, primero se debe adquirir una conexión y después establecer el modo compartido:

```elixir
setup do
  :ok = Ecto.Adapters.SQL.Sandbox.checkout(Repo)

  Ecto.Adapters.SQL.Sandbox.mode(
    Repo,
    {:shared, self()}
  )
end
```

**Limitación:** compartir una conexión entre pruebas no es compatible con la ejecución concurrente segura de esas pruebas. El modo compartido se utiliza normalmente con pruebas síncronas (`async: false`).

---

## 3. Comparación de los modos

| Modo | Checkout explícito | Procesos secundarios | Concurrencia |
|---|---|---|---|
| `:auto` | No en el flujo habitual | Administración automática | Depende del uso y configuración |
| `:manual` | Sí | Requieren autorización o ownership | Sí, con conexiones independientes |
| `{:shared, pid}` | Sí, antes de compartir | Pueden utilizar la conexión compartida | No para pruebas que comparten esa conexión |

---

## 4. Patrón recomendado para pruebas

Para un proyecto Umbrella como Workhorse Service, una configuración inicial razonable es mantener el Repo en modo manual:

```elixir
# test/test_helper.exs

ExUnit.start(max_cases: 4)

Ecto.Adapters.SQL.Sandbox.mode(
  WorkhorseServiceJobs.Repo,
  :manual
)
```

Después, cada prueba debe adquirir su propio ownership.

En versiones modernas de Ecto SQL se puede utilizar `start_owner!/2` y `stop_owner/1`:

```elixir
setup tags do
  pid =
    Ecto.Adapters.SQL.Sandbox.start_owner!(
      WorkhorseServiceJobs.Repo,
      shared: not tags[:async]
    )

  on_exit(fn ->
    Ecto.Adapters.SQL.Sandbox.stop_owner(pid)
  end)

  :ok
end
```

Este patrón tiene dos comportamientos:

- Para pruebas síncronas (`async: false`), `shared: true` permite que los procesos secundarios utilicen la conexión compartida.
- Para pruebas asíncronas (`async: true`), `shared: false` mantiene ownership independiente para cada prueba.

De esta forma, las pruebas asíncronas pueden utilizar conexiones independientes, mientras que las pruebas síncronas pueden compartir la conexión con procesos secundarios cuando sea necesario.

El ejemplo debe adaptarse a la versión de Ecto SQL del proyecto y a la configuración de sus tests. No se debe combinar indiscriminadamente con otro `checkout/1` para el mismo proceso.

---

## 5. Diferencia entre `max_cases` y `pool_size`

Son parámetros independientes:

| Parámetro | Configuración | Responsabilidad |
|---|---|---|
| `max_cases` | `ExUnit.start/1` | Limita cuántos casos de prueba ejecuta ExUnit simultáneamente |
| `pool_size` | Configuración del Repo | Determina cuántas conexiones administra el pool de Postgrex |

Ejemplo:

```elixir
# test/test_helper.exs
ExUnit.start(max_cases: 4)
```

```elixir
# config/test.exs
config :workhorse_service_jobs, WorkhorseServiceJobs.Repo,
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: 10
```

Limitar `max_cases` no reduce automáticamente `pool_size`. Del mismo modo, reducir `pool_size` no limita directamente la concurrencia de ExUnit.

Es importante dimensionar ambos valores de acuerdo con la carga de pruebas y el límite de conexiones disponible en PostgreSQL.

---

## 6. Consideraciones para Workhorse Service

En una arquitectura Umbrella conviene identificar qué aplicación es propietaria de cada Repo y asegurarse de que cada Repo tenga una sola instancia supervisada por entorno.

Para revisar las declaraciones de repositorios:

```bash
grep -R "use Ecto.Repo" apps/
```

Para localizar referencias a los repositorios:

```bash
grep -R "WorkhorseServiceJobs.Repo\|WorkhorseService.Repo" apps/*/lib/
```

También se puede consultar el límite de conexiones de PostgreSQL:

```sql
SHOW max_connections;
```

Y revisar las conexiones activas:

```sql
SELECT
    datname,
    usename,
    state,
    count(*)
FROM pg_stat_activity
GROUP BY datname, usename, state
ORDER BY count(*) DESC;
```

---

## 7. Resumen

- `:auto`: el Sandbox administra automáticamente la asignación de conexiones.
- `:manual`: cada proceso de prueba debe adquirir una conexión o recibir autorización.
- `{:shared, pid}`: permite que varios procesos utilicen la conexión del propietario indicado; no es apropiado para pruebas concurrentes que comparten esa conexión.
- `max_cases`: controla la concurrencia de ExUnit.
- `pool_size`: controla el tamaño del pool de conexiones Postgrex.
- `start_owner!/2` y `stop_owner/1`: ofrecen un patrón moderno para administrar ownership durante cada prueba.

### Documentación oficial

- [Ecto.Adapters.SQL.Sandbox](https://hexdocs.pm/ecto_sql/Ecto.Adapters.SQL.Sandbox.html)
- [ExUnit](https://hexdocs.pm/ex_unit/ExUnit.html)
- [Ecto SQL](https://hexdocs.pm/ecto_sql/)


---

## 8. ¿Dónde configurar los modos del Sandbox?

Hay dos niveles de configuración que conviene distinguir:

1. **Configuración global del Repo:** se establece normalmente en `test/test_helper.exs`.
2. **Ownership de cada prueba:** se configura en el módulo de tests o, preferiblemente, en un `CaseTemplate` reutilizable.

### 8.1. Modo `:auto`

En el `test_helper.exs` de la aplicación que posee el Repo:

```elixir
ExUnit.start(max_cases: 4)

Ecto.Adapters.SQL.Sandbox.mode(
  WorkhorseServiceJobs.Repo,
  :auto
)
```

El modo `:auto` permite que el Sandbox administre automáticamente la asignación de conexiones. No requiere que cada test llame manualmente a `checkout/1`.

### 8.2. Modo `:manual` (recomendado para controlar el ownership)

En `test_helper.exs`:

```elixir
ExUnit.start(max_cases: 4)

Ecto.Adapters.SQL.Sandbox.mode(
  WorkhorseServiceJobs.Repo,
  :manual
)
```

Después, cada test o módulo de pruebas debe adquirir ownership. Una opción moderna es `start_owner!/2`:

```elixir
setup tags do
  owner =
    Ecto.Adapters.SQL.Sandbox.start_owner!(
      WorkhorseServiceJobs.Repo,
      shared: not tags[:async]
    )

  on_exit(fn ->
    Ecto.Adapters.SQL.Sandbox.stop_owner(owner)
  end)

  :ok
end
```

Este `setup` pertenece al módulo de pruebas, después de `use ExUnit.Case`, no al `test_helper.exs`.

Si varios módulos necesitan la misma configuración, se puede colocar el `setup` en un `ExUnit.CaseTemplate`, por ejemplo:

`test/support/data_case.ex`

```elixir
defmodule WorkhorseServiceJobs.DataCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      alias WorkhorseServiceJobs.Repo
      import Ecto
      import Ecto.Changeset
      import Ecto.Query
    end
  end

  setup tags do
    owner =
      Ecto.Adapters.SQL.Sandbox.start_owner!(
        WorkhorseServiceJobs.Repo,
        shared: not tags[:async]
      )

    on_exit(fn ->
      Ecto.Adapters.SQL.Sandbox.stop_owner(owner)
    end)

    :ok
  end
end
```

Los módulos que necesiten acceso a la base de datos pueden utilizarlo así:

```elixir
defmodule WorkhorseServiceJobsTest do
  use WorkhorseServiceJobs.DataCase, async: true

  test "example" do
    # El test puede utilizar WorkhorseServiceJobs.Repo.
  end
end
```

Asegúrate de que `test/support` esté incluido en la compilación de tests. En un proyecto Mix estándar suele configurarse en `mix.exs` mediante `elixirc_paths/1`, por ejemplo:

```elixir
defp elixirc_paths(:test), do: ["lib", "test/support"]
defp elixirc_paths(_), do: ["lib"]
```

### 8.3. Modo compartido `{:shared, pid}`

Este modo se establece con `mode/2`, normalmente en un contexto de prueba síncrono que ya adquirió una conexión:

```elixir
# En un módulo de pruebas síncronas o en su setup:
setup do
  :ok = Ecto.Adapters.SQL.Sandbox.checkout(
    WorkhorseServiceJobs.Repo
  )

  Ecto.Adapters.SQL.Sandbox.mode(
    WorkhorseServiceJobs.Repo,
    {:shared, self()}
  )

  :ok
end
```

Aquí `self()` es el PID del proceso que será propietario de la conexión compartida.

**Importante:** `mode/2` cambia el modo del pool del Repo; no es una opción local de un test. Por ello, no conviene alternar entre `:manual` y `{:shared, self()}` desde tests que se ejecutan concurrentemente. El modo compartido no es apropiado para pruebas asíncronas que necesitan ownership independiente.

---

## 9. `shared: not tags[:async]` frente a `{:shared, self()}`

Aunque ambos mecanismos permiten que procesos secundarios utilicen una conexión compartida, operan en niveles diferentes.

### `shared: not tags[:async]`

Se pasa como opción a `start_owner!/2`:

```elixir
owner =
  Ecto.Adapters.SQL.Sandbox.start_owner!(
    Repo,
    shared: not tags[:async]
  )
```

El valor depende de la etiqueta `:async` del módulo de pruebas:

- Si el módulo usa `async: true`, `tags[:async]` es `true` y la expresión produce `shared: false`. El test mantiene ownership independiente.
- Si el módulo usa `async: false` (o no habilita async), `tags[:async]` es `nil`/falso y la expresión produce `shared: true`. Los procesos secundarios pueden compartir la conexión del owner.

Así, el helper adapta el ownership al tipo de prueba sin cambiar globalmente el modo del Repo.

### `{:shared, self()}`

Se pasa a `Ecto.Adapters.SQL.Sandbox.mode/2`:

```elixir
Ecto.Adapters.SQL.Sandbox.mode(
  Repo,
  {:shared, self()}
)
```

Establece el modo compartido del pool, utilizando el PID actual como propietario de la conexión compartida. No se adapta automáticamente a `async: true` o `async: false`.

### Comparación

| Aspecto | `shared: not tags[:async]` | `{:shared, self()}` |
|---|---|---|
| Función | Opción de `start_owner!/2` | Modo del pool mediante `mode/2` |
| Alcance | Configuración del owner de una prueba | Modo del Repo/pool |
| Decide según `async` | Sí, si se usa `tags[:async]` | No |
| Uso habitual | Ownership por test | Compartir explícitamente el pool |
| Pruebas concurrentes | Compatible cuando cada test tiene owner independiente | No es adecuado para tests que comparten ese owner |

**Recomendación para Workhorse Service:** mantener `:manual` en el `test_helper.exs` y centralizar `start_owner!/2` en un `DataCase` por aplicación que utilice Ecto. Utiliza `shared: not tags[:async]` para adaptar el ownership a cada módulo de pruebas. Reserva `{:shared, pid}` para escenarios síncronos específicos donde quieras configurar explícitamente el modo compartido del Repo.

---

## 10. Ubicación de cada configuración: resumen

| Elemento | Ubicación habitual | Propósito |
|---|---|---|
| `ExUnit.start(max_cases: 4)` | `test/test_helper.exs` | Inicializa ExUnit y limita la concurrencia |
| `Sandbox.mode(Repo, :manual)` | `test/test_helper.exs` | Configura el modo global del Repo para la suite |
| `Sandbox.mode(Repo, :auto)` | `test/test_helper.exs` | Configura el modo automático del Repo |
| `Sandbox.mode(Repo, {:shared, self()})` | Setup síncrono específico | Activa el modo compartido del pool |
| `Sandbox.start_owner!/2` | `setup` de un módulo o `CaseTemplate` | Crea ownership para una prueba |
| `Sandbox.stop_owner/1` | `on_exit` del mismo setup | Libera el ownership |
| `shared: not tags[:async]` | Opciones de `start_owner!/2` | Adapta el uso compartido al tipo de prueba |

En un Umbrella, cada aplicación que tenga su propio Repo debe configurar y administrar su Sandbox correspondiente en su entorno de pruebas. Evita iniciar o cambiar el modo del mismo Repo desde múltiples módulos de prueba concurrentes.

