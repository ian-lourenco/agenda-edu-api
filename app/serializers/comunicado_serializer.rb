class ComunicadoSerializer < ApplicationSerializer
  def as_json
    base_attributes.merge(
      attachment_url: attachment_url,
      recipients: object.comunicado_recipients.map { |r| recipient_json(r) }
    )
  end

  private

  def base_attributes
    {
      id: object.id,
      title: object.title,
      content: object.content,
      status: object.status,
      school_id: object.school_id,
      created_at: object.created_at,
      updated_at: object.updated_at
    }
  end

  def attachment_url
    return unless object.attachment.attached?

    Rails.application.routes.url_helpers.rails_blob_path(object.attachment, only_path: true)
  end

  def recipient_json(recipient)
    { type: recipient.recipient_type, id: recipient.recipient_id }
  end
end
