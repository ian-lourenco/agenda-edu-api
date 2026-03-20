require 'rails_helper'

RSpec.describe Comunicado, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:school) }
    it { is_expected.to have_many(:comunicado_recipients).dependent(:destroy) }
    it { is_expected.to have_one_attached(:attachment) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:content) }
    it { is_expected.to define_enum_for(:status).with_values(draft: 0, sent: 1) }
  end
end
