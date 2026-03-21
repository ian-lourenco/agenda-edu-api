class RecipientsQuery < ApplicationQuery
  def initialize(comunicado:)
    @comunicado = comunicado
  end

  def call
    guardian_ids = Set.new
    @comunicado.comunicado_recipients.each { |r| guardian_ids.merge(ids_for(r)) }
    guardian_ids.to_a
  end

  private

  def ids_for(recipient)
    case recipient.recipient_type
    when 'School' then school_guardian_ids(recipient.recipient_id)
    when 'Turma' then turma_guardian_ids(recipient.recipient_id)
    when 'Student' then student_guardian_ids(recipient.recipient_id)
    else []
    end
  end

  def school_guardian_ids(school_id)
    Guardian.joins(students: { student_turmas: :turma })
            .where(turmas: { school_id: school_id })
            .distinct.pluck(:id)
  end

  def turma_guardian_ids(turma_id)
    Guardian.joins(students: :student_turmas)
            .where(student_turmas: { turma_id: turma_id })
            .distinct.pluck(:id)
  end

  def student_guardian_ids(student_id)
    Guardian.joins(:student_guardians)
            .where(student_guardians: { student_id: student_id })
            .distinct.pluck(:id)
  end
end
