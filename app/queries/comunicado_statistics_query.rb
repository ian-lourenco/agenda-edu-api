class ComunicadoStatisticsQuery < ApplicationQuery
  def initialize(comunicado:)
    @comunicado = comunicado
  end

  def call
    total  = @comunicado.deliveries.count
    read   = @comunicado.deliveries.read.count
    unread = total - read

    {
      total: total,
      read: read,
      unread: unread,
      read_percentage: total.zero? ? 0.0 : (read.to_f / total * 100).round(2)
    }
  end
end
