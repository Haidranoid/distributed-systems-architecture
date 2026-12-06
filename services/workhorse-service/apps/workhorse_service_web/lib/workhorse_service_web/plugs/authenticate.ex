defmodule WorkhorseServiceWeb.Plugs.Authenticate do
  @moduledoc """
  Authenticates incoming HTTP requests using JWT Bearer tokens.
  """

  import Plug.Conn

  alias WorkhorseService.Auth.Jwt
  alias WorkhorseServiceDomain.Identity

  def init(opts), do: opts

  def call(conn, _opts) do
    with {:ok, token} <- fetch_bearer_token(conn),
         {:ok, claims} <- Jwt.verify_access_token(token),
         {:ok, scope} <- Identity.build_scope(claims) do
      assign(conn, :current_scope, scope)
    else
      {:error, reason} ->
        unauthorized(conn, reason)
    end
  end

  defp unauthorized(conn, reason) do
    error_message = error_to_string(reason)

    payload =
      Jason.encode!(%{
        error: "unauthorized",
        message: error_message
      })

    conn
    |> put_resp_content_type("application/json")
    |> send_resp(:unauthorized, payload)
    |> halt()
  end

  defp fetch_bearer_token(conn) do
    case get_req_header(conn, "authorization") do
      ["Bearer " <> token] when token != "" ->
        {:ok, token}

      _ ->
        {:error, :missing_or_invalid_authorization_header}
    end
  end

  defp error_to_string(reason) when is_atom(reason) do
    reason
    |> Atom.to_string()
    |> String.replace("_", " ")
    |> String.capitalize()
  end

  defp error_to_string(_), do: "Unknown Error"
end
