require 'rails_helper'

RSpec.describe MarkAsRead do
  let(:school) { create(:school) }
  let(:comunicado) { create(:comunicado, school: school, status: :sent) }
  let(:guardian) { create(:guardian) }

  describe '.call' do
    context 'when delivery exists and is unread' do
      let!(:delivery) { create(:delivery, comunicado: comunicado, guardian: guardian) }

      it 'returns a success result' do
        expect(described_class.call(comunicado: comunicado, guardian: guardian)).to be_success
      end

      it 'sets read_at on the delivery' do
        described_class.call(comunicado: comunicado, guardian: guardian)
        expect(delivery.reload.read_at).not_to be_nil
      end
    end

    context 'when delivery is already read' do
      let!(:delivery) { create(:delivery, comunicado: comunicado, guardian: guardian, read_at: 1.hour.ago) }

      it 'returns a success result' do
        expect(described_class.call(comunicado: comunicado, guardian: guardian)).to be_success
      end

      it 'does not overwrite the original read_at' do
        original_read_at = delivery.read_at
        described_class.call(comunicado: comunicado, guardian: guardian)
        expect(delivery.reload.read_at).to be_within(1.second).of(original_read_at)
      end
    end

    context 'when no delivery exists for the guardian' do
      it 'returns a failure result' do
        expect(described_class.call(comunicado: comunicado, guardian: guardian)).to be_failure
      end
    end
  end
end
