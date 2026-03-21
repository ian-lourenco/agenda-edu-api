class DestroyComunicado < ApplicationService
  def initialize(comunicado:)
    @comunicado = comunicado
  end

  def call
    @comunicado.destroy!
    SuccessResult.new(message: 'Comunicado deleted successfully')
  rescue ActiveRecord::RecordNotDestroyed => e
    FailureResult.new(message: 'Failed to delete comunicado', data: { errors: e.message })
  end
end
