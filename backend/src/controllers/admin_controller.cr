module Urlku
  struct AdminLoginRequest
    include JSON::Serializable

    getter username : String?
    getter password : String?
  end

  class AdminController
    def initialize(@auth : AdminAuth)
    end

    # POST /api/admin/login  {"username": "...", "password": "..."}
    def login(env : HTTP::Server::Context) : String
      Http.guard(env) do
        ensure_enabled!
        req = begin
          AdminLoginRequest.from_json(Http.read_body(env))
        rescue JSON::ParseException
          raise AppError.new("INVALID_JSON", "Format request tidak valid.")
        end

        token = @auth.login(req.username || "", req.password || "")
        raise AppError.new("INVALID_CREDENTIALS", "Username atau password salah.", 401) unless token
        Http.json(env, 200, {token: token, expires_in: @auth.ttl.total_seconds.to_i})
      end
    end

    # GET /api/admin/me  (Authorization: Bearer <token>)
    def me(env : HTTP::Server::Context) : String
      Http.guard(env) do
        ensure_enabled!
        header = env.request.headers["Authorization"]?
        token = header.try { |h| h.starts_with?("Bearer ") ? h[7..] : nil }
        raise AppError.new("UNAUTHORIZED", "Silakan login dulu.", 401) unless @auth.valid?(token)
        Http.json(env, 200, {admin: true})
      end
    end

    private def ensure_enabled! : Nil
      return if @auth.enabled?
      raise AppError.new("ADMIN_DISABLED", "Login admin belum dikonfigurasi di server.", 503)
    end
  end
end
