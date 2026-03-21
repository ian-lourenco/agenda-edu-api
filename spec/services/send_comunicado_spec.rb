require 'rails_helper'

RSpec.describe SendComunicado do
  let(:school) { create(:school) }
  let(:comunicado) { create(:comunicado, school: school) }

  describe '.call' do
    context 'when comunicado is draft' do
      it 'returns a success result' do
        expect(described_class.call(comunicado: comunicado)).to be_success
      end

      it 'changes the status to sent' do
        described_class.call(comunicado: comunicado)
        expect(comunicado.reload.status).to eq('sent')
      end

      it 'enqueues ProcessDeliveriesJob' do
        expect { described_class.call(comunicado: comunicado) }
          .to have_enqueued_job(ProcessDeliveriesJob).with(comunicado.id)
      end
    end

    context 'when comunicado is already sent' do
      let(:comunicado) { create(:comunicado, school: school, status: :sent) }

      it 'returns a failure result' do
        expect(described_class.call(comunicado: comunicado)).to be_failure
      end

      it 'does not enqueue a job' do
        expect { described_class.call(comunicado: comunicado) }
          .not_to have_enqueued_job(ProcessDeliveriesJob)
      end
    end
  end
end
