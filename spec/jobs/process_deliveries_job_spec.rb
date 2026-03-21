require 'rails_helper'

RSpec.describe ProcessDeliveriesJob do
  let(:school) { create(:school) }
  let(:turma) { create(:turma, school: school) }
  let(:student) { create(:student) }
  let(:guardian) { create(:guardian) }
  let(:comunicado) { create(:comunicado, school: school, status: :sent) }

  before do
    create(:student_turma, student: student, turma: turma)
    create(:student_guardian, student: student, guardian: guardian)
    create(:comunicado_recipient, comunicado: comunicado, recipient: turma)
  end

  describe '#perform' do
    it 'creates a delivery record for each guardian' do
      expect { described_class.new.perform(comunicado.id) }
        .to change(Delivery, :count).by(1)
    end

    it 'sets the correct comunicado on the delivery' do
      described_class.new.perform(comunicado.id)
      expect(Delivery.last.comunicado_id).to eq(comunicado.id)
    end

    it 'sets the correct guardian on the delivery' do
      described_class.new.perform(comunicado.id)
      expect(Delivery.last.guardian_id).to eq(guardian.id)
    end

    it 'leaves read_at as nil' do
      described_class.new.perform(comunicado.id)
      expect(Delivery.last.read_at).to be_nil
    end

    it 'skips duplicate deliveries without raising' do
      create(:delivery, comunicado: comunicado, guardian: guardian)
      expect { described_class.new.perform(comunicado.id) }
        .not_to change(Delivery, :count)
    end

    context 'when there are no recipients' do
      let(:empty_comunicado) { create(:comunicado, school: school, status: :sent) }

      it 'does not create any deliveries' do
        expect { described_class.new.perform(empty_comunicado.id) }
          .not_to change(Delivery, :count)
      end
    end
  end
end
