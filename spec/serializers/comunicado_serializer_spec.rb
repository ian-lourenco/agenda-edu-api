require 'rails_helper'

RSpec.describe ComunicadoSerializer do
  subject(:json) { described_class.new(comunicado).as_json }

  let(:school) { create(:school) }
  let(:comunicado) { create(:comunicado, school: school) }

  it 'includes all expected keys' do
    expect(json.keys).to match_array(%i[
                                       id title content status school_id attachment_url recipients created_at updated_at
                                     ])
  end

  it { expect(json[:id]).to eq(comunicado.id) }
  it { expect(json[:title]).to eq(comunicado.title) }
  it { expect(json[:content]).to eq(comunicado.content) }
  it { expect(json[:status]).to eq('draft') }
  it { expect(json[:school_id]).to eq(school.id) }

  context 'without attachment' do
    it 'returns nil for attachment_url' do
      expect(json[:attachment_url]).to be_nil
    end
  end

  context 'without recipients' do
    it 'returns an empty array' do
      expect(json[:recipients]).to eq([])
    end
  end

  context 'with recipients' do
    let!(:recipient) { create(:comunicado_recipient, comunicado: comunicado) }

    it 'includes recipient type and id' do
      comunicado.reload
      expect(json[:recipients]).to include(
        { type: recipient.recipient_type, id: recipient.recipient_id }
      )
    end
  end
end
