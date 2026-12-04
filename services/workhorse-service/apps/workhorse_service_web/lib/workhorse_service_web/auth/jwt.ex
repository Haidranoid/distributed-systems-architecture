defmodule WorkhorseServiceWeb.Auth.Jwt do
  @config_app :workhorse_service_web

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
end
