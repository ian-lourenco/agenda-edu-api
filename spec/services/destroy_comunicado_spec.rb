require 'rails_helper'

RSpec.describe DestroyComunicado do
  let(:school) { create(:school) }
  let(:comunicado) { create(:comunicado, school: school) }

  describe '.call' do
    it 'returns a success result' do
      expect(described_class.call(comunicado: comunicado)).to be_success
    end

    it 'destroys the comunicado' do
      comunicado
      expect { described_class.call(comunicado: comunicado) }
        .to change(Comunicado, :count).by(-1)
    end

    it 'cascades destruction to recipients' do
      create(:comunicado_recipient, comunicado: comunicado)
      expect { described_class.call(comunicado: comunicado) }
        .to change(ComunicadoRecipient, :count).by(-1)
    end
  end
end
