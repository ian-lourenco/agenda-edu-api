class SendComunicado < ApplicationService
  def initialize(comunicado:)
    @comunicado = comunicado
  end

  def call
    return FailureResult.new(message: 'Comunicado is already sent') unless @comunicado.draft?

    @comunicado.update!(status: :sent)
    ProcessDeliveriesJob.perform_later(@comunicado.id)

    SuccessResult.new(data: @comunicado, message: 'Comunicado sent successfully')
  rescue ActiveRecord::RecordInvalid => e
    FailureResult.new(message: e.message)
  end
end
