require "openssl/hmac"
require "random/secure"

module Urlku
  # Single admin account whose credentials come only from the environment
  # (ADMIN_USERNAME / ADMIN_PASSWORD), never from source code.
  # Sessions are stateless HMAC-signed tokens: "<expires_unix>.<signature>".
  class AdminAuth
    getter ttl : Time::Span

    def initialize(@username : String, @password : String, secret : String, @ttl : Time::Span = 12.hours)
      # Without an explicit secret, a random one is generated: sessions then
      # simply end when the server restarts.
      @secret = secret.empty? ? Random::Secure.hex(32) : secret
    end

    def enabled? : Bool
      !@username.empty? && !@password.empty?
    end

    # Returns a session token, or nil when the credentials are wrong.
    def login(username : String, password : String) : String?
      return nil unless enabled?
      # Compare digests so neither the length nor the content leaks via timing,
      # and check both fields every time.
      user_ok = Crypto::Subtle.constant_time_compare(digest(username), digest(@username))
      pass_ok = Crypto::Subtle.constant_time_compare(digest(password), digest(@password))
      return nil unless user_ok & pass_ok

      expires = (Time.utc + @ttl).to_unix
      "#{expires}.#{sign(expires.to_s)}"
    end

    def valid?(token : String?) : Bool
      return false unless enabled? && token
      expires_str, _, signature = token.partition('.')
      expires = expires_str.to_i64?
      return false if expires.nil? || signature.empty?
      return false if Time.utc.to_unix >= expires
      Crypto::Subtle.constant_time_compare(signature, sign(expires_str))
    end

    private def sign(data : String) : String
      OpenSSL::HMAC.hexdigest(:sha256, @secret, "#{@username}:#{data}")
    end

    private def digest(value : String) : Bytes
      Digest::SHA256.digest(value)
    end
  end
end
