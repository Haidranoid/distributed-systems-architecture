defmodule WorkhorseServiceWeb.Auth.Jwt do
  @config_app :workhorse_service_web

  @doc """
  Loads authentication-public.key file
  """
  def public_key do
    path = Application.fetch_env!(@config_app, :jwt_public_key_path)

    der =
      path
      |> File.read!()
      |> String.trim()
      |> Base.decode64!()

    rsa_key =
      :public_key.pem_entry_decode({:SubjectPublicKeyInfo, der, :not_encrypted})

    JOSE.JWK.from_key(rsa_key)
  end

  @doc """
  Verify signature with RS256
  """
  def verify_signature(token) when is_binary(token) do
    jwk = public_key()

    case JOSE.JWT.verify_strict(jwk, ["RS256"], token) do
      {true, %JOSE.JWT{fields: claims}, _jws} ->
        {:ok, claims}

      {false, _jwt, _jws} ->
        {:error, :invalid_signature}
    end
  end

  @doc """
  Verify token integrity and its claims 
  """
  def verify_access_token(token) when is_binary(token) do
    with {:ok, claims} <- verify_signature(token),
         :ok <- validate_claims(claims) do
      {:ok, claims}
    end
  end

  defp validate_claims(claims) do
    issuer = Application.fetch_env!(@config_app, :jwt_issuer)
    audience = Application.fetch_env!(@config_app, :jwt_audience)

    now = System.system_time(:second)

    with :ok <- validate_issuer(claims, issuer),
         :ok <- validate_audience(claims, audience),
         :ok <- validate_expiration(claims, now),
         :ok <- validate_issued_at(claims, now),
         :ok <- validate_subject(claims),
         :ok <- validate_roles(claims),
         :ok <- validate_scope(claims) do
      :ok
    end
  end

  defp validate_issuer(claims, expected_issuer) do
    if claims["iss"] == expected_issuer, do: :ok, else: {:error, :invalid_issuer}
  end

  defp validate_audience(claims, expected_audience) do
    audiences =
      case claims["aud"] do
        audience when is_binary(audience) ->
          [audience]

        audiences when is_list(audiences) ->
          audiences

        _ ->
          []
      end

    if expected_audience in audiences, do: :ok, else: {:error, :invalid_audience}
  end

  defp validate_expiration(claims, now) do
    case claims["exp"] do
      exp when is_integer(exp) and exp > now ->
        :ok

      _ ->
        {:error, :expired_token}
    end
  end

  defp validate_issued_at(claims, now) do
    case claims["iat"] do
      iat when is_integer(iat) and iat <= now ->
        :ok

      _ ->
        {:error, :invalid_issued_at}
    end
  end

  defp validate_subject(claims) do
    case claims["sub"] do
      sub when is_binary(sub) ->
        if String.trim(sub) != "" do
          :ok
        else
          {:error, :invalid_subject}
        end

      _ ->
        {:error, :invalid_subject}
    end
  end

  defp validate_roles(claims) do
    case claims["roles"] do
      roles when is_list(roles) and roles != [] ->
        if Enum.all?(roles, &(is_binary(&1) and String.trim(&1) != "")) do
          :ok
        else
          {:error, :invalid_roles}
        end

      _ ->
        {:error, :invalid_roles}
    end
  end

  defp validate_scope(claims) do
    case claims["scope"] do
      scope when is_binary(scope) ->
        if String.trim(scope) != "" do
          :ok
        else
          {:error, :invalid_scope}
        end

      _ ->
        {:error, :invalid_scope}
    end
  end
end
