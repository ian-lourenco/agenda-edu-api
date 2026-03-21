class ProcessDeliveriesJob < ApplicationJob
  queue_as :delivery_records

  def perform(comunicado_id)
    comunicado = Comunicado.find(comunicado_id)
    guardian_ids = RecipientsQuery.call(comunicado: comunicado)

    return if guardian_ids.empty?

    now = Time.current
    rows = guardian_ids.map do |guardian_id|
      { comunicado_id: comunicado_id, guardian_id: guardian_id, created_at: now, updated_at: now }
    end

    rows.each_slice(1000) do |batch|
      Delivery.insert_all(batch, unique_by: %i[comunicado_id guardian_id]) # rubocop:disable Rails/SkipsModelValidations
    end
  end
end
