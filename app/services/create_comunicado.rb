class CreateComunicado < ApplicationService
  def initialize(school:, params:)
    @school = school
    @params = params
  end

  def call
    ActiveRecord::Base.transaction do
      comunicado = @school.comunicados.new(comunicado_params)
      comunicado.save!
      build_recipients!(comunicado)
      comunicado.comunicado_recipients.reload
      SuccessResult.new(data: comunicado, message: 'Comunicado created successfully')
    end
  rescue ActiveRecord::RecordInvalid => e
    FailureResult.new(
      message: 'Failed to create comunicado',
      data: { errors: e.record.errors.full_messages }
    )
  rescue ArgumentError => e
    FailureResult.new(message: e.message)
  end

  private

  def comunicado_params
    @params.slice(:title, :content, :attachment)
  end

  def build_recipients!(comunicado)
    recipients = @params[:recipients] || []
    recipients.each do |recipient|
      type = recipient[:type].to_s
      raise ArgumentError, "Invalid recipient type: #{type}" unless ComunicadoRecipient::RECIPIENT_TYPES.include?(type)

      comunicado.comunicado_recipients.create!(recipient_type: type, recipient_id: recipient[:id])
    end
  end
end
