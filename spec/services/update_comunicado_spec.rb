require 'rails_helper'

RSpec.describe UpdateComunicado do
  let(:school) { create(:school) }
  let(:comunicado) { create(:comunicado, school: school) }

  context 'when comunicado is draft' do
    context 'with valid params' do
      let(:params) { { title: 'Updated title', content: 'Updated content' } }

      it 'returns a success result' do
        expect(described_class.call(comunicado: comunicado, params: params)).to be_success
      end

      it 'updates the comunicado attributes' do
        described_class.call(comunicado: comunicado, params: params)
        expect(comunicado.reload.title).to eq('Updated title')
      end
    end

    context 'when replacing recipients' do
      let(:turma) { create(:turma, school: school) }
      let(:other_turma) { create(:turma, school: school) }
      let(:params) { { recipients: [{ type: 'Turma', id: other_turma.id }] } }

      before { create(:comunicado_recipient, comunicado: comunicado, recipient: turma) }

      it 'replaces the existing recipients' do
        described_class.call(comunicado: comunicado, params: params)
        recipient_ids = comunicado.reload.comunicado_recipients.pluck(:recipient_id)
        expect(recipient_ids).to eq([other_turma.id])
      end
    end

    context 'when recipients key is absent' do
      let(:turma) { create(:turma, school: school) }
      let(:params) { { title: 'New title' } }

      before { create(:comunicado_recipient, comunicado: comunicado, recipient: turma) }

      it 'leaves recipients unchanged' do
        expect { described_class.call(comunicado: comunicado, params: params) }
          .not_to change(ComunicadoRecipient, :count)
      end
    end

    context 'with invalid params' do
      let(:params) { { title: '' } }

      it 'returns a failure result' do
        expect(described_class.call(comunicado: comunicado, params: params)).to be_failure
      end

      it 'does not update the comunicado' do
        original_title = comunicado.title
        described_class.call(comunicado: comunicado, params: params)
        expect(comunicado.reload.title).to eq(original_title)
      end
    end
  end

  context 'when comunicado is sent' do
    let(:comunicado) { create(:comunicado, school: school, status: :sent) }
    let(:params) { { title: 'New title' } }

    it 'returns a failure result' do
      expect(described_class.call(comunicado: comunicado, params: params)).to be_failure
    end

    it 'does not update the comunicado' do
      original_title = comunicado.title
      described_class.call(comunicado: comunicado, params: params)
      expect(comunicado.reload.title).to eq(original_title)
    end
  end
end
