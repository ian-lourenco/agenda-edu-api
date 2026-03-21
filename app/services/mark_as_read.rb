class MarkAsRead < ApplicationService
  def initialize(comunicado:, guardian:)
    @comunicado = comunicado
    @guardian = guardian
  end

  def call
    delivery = Delivery.find_by(comunicado: @comunicado, guardian: @guardian)
    return FailureResult.new(message: 'Delivery not found for this guardian') unless delivery
    return SuccessResult.new(message: 'Already read') if delivery.read_at.present?

    delivery.update!(read_at: Time.current)
    SuccessResult.new(data: delivery, message: 'Marked as read')
  rescue ActiveRecord::RecordInvalid => e
    FailureResult.new(message: e.message)
  end
end
