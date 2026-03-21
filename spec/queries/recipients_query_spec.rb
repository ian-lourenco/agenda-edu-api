require 'rails_helper'

RSpec.describe RecipientsQuery do
  let(:school) { create(:school) }
  let(:turma) { create(:turma, school: school) }
  let(:student) { create(:student) }
  let(:guardian) { create(:guardian) }
  let(:comunicado) { create(:comunicado, school: school) }

  before do
    create(:student_turma, student: student, turma: turma)
    create(:student_guardian, student: student, guardian: guardian)
  end

  describe '.call' do
    context 'when recipient is a School' do
      before { create(:comunicado_recipient, comunicado: comunicado, recipient: school) }

      it 'returns guardian ids for all students in the school' do
        expect(described_class.call(comunicado: comunicado)).to include(guardian.id)
      end

      it 'does not return guardians outside the school' do
        other_guardian = create(:guardian)
        expect(described_class.call(comunicado: comunicado)).not_to include(other_guardian.id)
      end
    end

    context 'when recipient is a Turma' do
      before { create(:comunicado_recipient, comunicado: comunicado, recipient: turma) }

      it 'returns guardian ids for students in the turma' do
        expect(described_class.call(comunicado: comunicado)).to include(guardian.id)
      end

      it 'does not return guardians from other turmas' do
        other_turma = create(:turma, school: school)
        other_student = create(:student)
        other_guardian = create(:guardian)
        create(:student_turma, student: other_student, turma: other_turma)
        create(:student_guardian, student: other_student, guardian: other_guardian)

        expect(described_class.call(comunicado: comunicado)).not_to include(other_guardian.id)
      end
    end

    context 'when recipient is a Student' do
      before { create(:comunicado_recipient, comunicado: comunicado, recipient: student) }

      it 'returns guardian ids for the student' do
        expect(described_class.call(comunicado: comunicado)).to include(guardian.id)
      end
    end

    context 'when a guardian appears via multiple recipient paths' do
      let(:other_turma) { create(:turma, school: school) }

      before do
        create(:student_turma, student: student, turma: other_turma)
        create(:comunicado_recipient, comunicado: comunicado, recipient: turma)
        create(:comunicado_recipient, comunicado: comunicado, recipient: other_turma)
      end

      it 'returns each guardian id only once' do
        ids = described_class.call(comunicado: comunicado)
        expect(ids.count(guardian.id)).to eq(1)
      end
    end

    context 'when there are no recipients' do
      it 'returns an empty array' do
        expect(described_class.call(comunicado: comunicado)).to eq([])
      end
    end
  end
end
