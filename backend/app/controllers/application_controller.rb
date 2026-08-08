class ApplicationController < ActionController::API
  include JsonSerializers

  class AuthenticationError < StandardError; end
  class AuthorizationError < StandardError; end

  class ValidationError < StandardError
    attr_reader :messages

    def initialize(messages)
      @messages = Array(messages)
      super(@messages.join(", "))
    end
  end

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :render_record_invalid
  rescue_from AuthenticationError, with: :render_unauthorized
  rescue_from AuthorizationError, with: :render_forbidden
  rescue_from ValidationError, with: :render_validation_error
  # 不正なenum文字列 (例: player_type: "invalid") 等はArgumentErrorになるため422として扱う
  rescue_from ArgumentError, with: :render_argument_error

  before_action :authenticate_request

  private

  def authenticate_request
    token = request.headers["Authorization"]&.split(" ")&.last
    raise AuthenticationError, "認証トークンがありません" if token.blank?

    payload = JsonWebToken.decode(token)
    @current_user = User.find_by(id: payload["user_id"])
    raise AuthenticationError, "無効なトークンです" if @current_user.nil?
  rescue JWT::DecodeError, JWT::ExpiredSignature
    raise AuthenticationError, "無効なトークンです"
  end

  def current_user
    @current_user
  end

  def current_player
    @current_player ||= current_user&.player
  end

  def authorize_admin!
    raise AuthorizationError, "管理者権限が必要です" unless current_user&.admin?
  end

  def render_not_found(exception)
    message = exception.message.presence || "リソースが見つかりません"
    render json: { errors: [message] }, status: :not_found
  end

  def render_unauthorized(exception)
    render json: { errors: [exception.message] }, status: :unauthorized
  end

  def render_forbidden(exception)
    render json: { errors: [exception.message] }, status: :forbidden
  end

  def render_validation_error(exception)
    render json: { errors: exception.messages }, status: :unprocessable_entity
  end

  def render_record_invalid(exception)
    render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
  end

  def render_argument_error(exception)
    render json: { errors: [exception.message] }, status: :unprocessable_entity
  end
end
