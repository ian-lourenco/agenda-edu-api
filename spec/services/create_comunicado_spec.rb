require 'rails_helper'

RSpec.describe CreateComunicado do
  let(:school) { create(:school) }
  let(:turma) { create(:turma, school: school) }

  describe '.call' do
    context 'with valid params and recipients' do
      let(:params) do
        { title: 'Reunião', content: 'Detalhes da reunião', recipients: [{ type: 'Turma', id: turma.id }] }
      end

      it 'returns a success result' do
        expect(described_class.call(school: school, params: params)).to be_success
      end

      it 'creates a comunicado' do
        expect { described_class.call(school: school, params: params) }
          .to change(Comunicado, :count).by(1)
      end

      it 'creates the associated recipients' do
        expect { described_class.call(school: school, params: params) }
          .to change(ComunicadoRecipient, :count).by(1)
      end

      it 'sets the comunicado status to draft' do
        result = described_class.call(school: school, params: params)
        expect(result.data.status).to eq('draft')
      end
    end

    context 'with valid params and no recipients' do
      let(:params) { { title: 'Aviso', content: 'Conteúdo do aviso' } }

      it 'returns a success result' do
        expect(described_class.call(school: school, params: params)).to be_success
      end

      it 'creates the comunicado' do
        expect { described_class.call(school: school, params: params) }
          .to change(Comunicado, :count).by(1)
      end

      it 'does not create recipients' do
        expect { described_class.call(school: school, params: params) }
          .not_to change(ComunicadoRecipient, :count)
      end
    end

    context 'with invalid comunicado params' do
      let(:params) { { title: '', content: '' } }

      it 'returns a failure result' do
        expect(described_class.call(school: school, params: params)).to be_failure
      end

      it 'does not create a comunicado' do
        expect { described_class.call(school: school, params: params) }
          .not_to change(Comunicado, :count)
      end
    end

    context 'when a recipient is invalid' do
      let(:params) do
        { title: 'Aviso', content: 'Conteúdo', recipients: [{ type: 'Invalid', id: 999 }] }
      end

      it 'returns a failure result' do
        expect(described_class.call(school: school, params: params)).to be_failure
      end

      it 'rolls back the comunicado creation' do
        expect { described_class.call(school: school, params: params) }
          .not_to change(Comunicado, :count)
      end
    end
  end
end
