# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Delivery, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:comunicado) }
    it { is_expected.to belong_to(:guardian) }
  end

  describe 'validations' do
    subject { create(:delivery) }

    it { is_expected.to validate_uniqueness_of(:guardian_id).scoped_to(:comunicado_id) }
  end

  describe 'scopes' do
    let!(:read_delivery) { create(:delivery, read_at: Time.current) }
    let!(:unread_delivery) { create(:delivery, read_at: nil) }

    describe '.read' do
      it 'includes deliveries with read_at set' do
        expect(described_class.read).to include(read_delivery)
      end

      it 'excludes deliveries without read_at' do
        expect(described_class.read).not_to include(unread_delivery)
      end
    end

    describe '.unread' do
      it 'includes deliveries without read_at' do
        expect(described_class.unread).to include(unread_delivery)
      end

      it 'excludes deliveries with read_at set' do
        expect(described_class.unread).not_to include(read_delivery)
      end
    end
  end
end
