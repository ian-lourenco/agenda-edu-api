require 'rails_helper'

RSpec.describe ComunicadoStatisticsQuery do
  subject(:stats) { described_class.call(comunicado: comunicado) }

  let(:school) { create(:school) }
  let(:comunicado) { create(:comunicado, school: school, status: :sent) }

  context 'when there are no deliveries' do
    it { expect(stats[:total]).to eq(0) }
    it { expect(stats[:read]).to eq(0) }
    it { expect(stats[:unread]).to eq(0) }

    it 'returns zero for read_percentage' do
      expect(stats[:read_percentage]).to eq(0.0)
    end
  end

  context 'when there are deliveries' do
    let(:guardians) { create_list(:guardian, 4) }

    before do
      create(:delivery, comunicado: comunicado, guardian: guardians[0], read_at: Time.current)
      create(:delivery, comunicado: comunicado, guardian: guardians[1], read_at: Time.current)
      create(:delivery, comunicado: comunicado, guardian: guardians[2])
      create(:delivery, comunicado: comunicado, guardian: guardians[3])
    end

    it 'returns the correct total' do
      expect(stats[:total]).to eq(4)
    end

    it 'returns the correct read count' do
      expect(stats[:read]).to eq(2)
    end

    it 'returns the correct unread count' do
      expect(stats[:unread]).to eq(2)
    end

    it 'returns the correct read_percentage' do
      expect(stats[:read_percentage]).to eq(50.0)
    end
  end
end
