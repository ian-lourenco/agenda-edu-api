class UpdateComunicado < ApplicationService
  def initialize(comunicado:, params:)
    @comunicado = comunicado
    @params = params
  end

  def call
    return FailureResult.new(message: 'Only draft comunicados can be updated') unless @comunicado.draft?

    ActiveRecord::Base.transaction do
      @comunicado.update!(comunicado_params)
      rebuild_recipients! if @params.key?(:recipients)
      @comunicado.comunicado_recipients.reload
      SuccessResult.new(data: @comunicado, message: 'Comunicado updated successfully')
    end
  rescue ActiveRecord::RecordInvalid => e
    FailureResult.new(
      message: 'Failed to update comunicado',
      data: { errors: e.record.errors.full_messages }
    )
  rescue ArgumentError => e
    FailureResult.new(message: e.message)
  end

  private

  def comunicado_params
    @params.slice(:title, :content, :attachment)
  end

  def rebuild_recipients!
    @comunicado.comunicado_recipients.destroy_all
    recipients = @params[:recipients] || []
    recipients.each do |recipient|
      type = recipient[:type].to_s
      raise ArgumentError, "Invalid recipient type: #{type}" unless ComunicadoRecipient::RECIPIENT_TYPES.include?(type)

      @comunicado.comunicado_recipients.create!(recipient_type: type, recipient_id: recipient[:id])
    end
  end
end
