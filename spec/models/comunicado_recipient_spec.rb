require 'rails_helper'

RSpec.describe ComunicadoRecipient, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:comunicado) }
    it { is_expected.to belong_to(:recipient) }
  end

  describe 'validations' do
    it { is_expected.to validate_inclusion_of(:recipient_type).in_array(%w[School Turma Student]) }
  end
end
