defmodule WorkhorseService.Auth.Jwt do
  import WorkhorseService.Auth.Utils

  @config_app :workhorse_service

  @doc """
  Loads authentication-public.key file
  """
  def get_public_key do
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
    jwk = get_public_key()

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
         :ok <- validate_claims(claims, @config_app) do
      {:ok, claims}
    end
  end
end
