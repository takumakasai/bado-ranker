# JWTのエンコード/デコードを行うユーティリティ。
# payload: { user_id, role, exp } を HS256、SECRET_KEY_BASEで署名する。
class JsonWebToken
  ALGORITHM = "HS256".freeze
  EXPIRATION = 24.hours

  def self.encode(exp: EXPIRATION.from_now, **payload)
    payload = payload.dup
    payload[:exp] = exp.to_i
    JWT.encode(payload, secret, ALGORITHM)
  end

  def self.decode(token)
    decoded = JWT.decode(token, secret, true, algorithm: ALGORITHM).first
    ActiveSupport::HashWithIndifferentAccess.new(decoded)
  end

  def self.secret
    Rails.application.secret_key_base
  end
end
