require 'rails_helper'

RSpec.describe Guardian, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:student_guardians).dependent(:destroy) }
    it { is_expected.to have_many(:students).through(:student_guardians) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }

    describe 'uniqueness' do
      subject { create(:guardian) }

      it { is_expected.to validate_uniqueness_of(:email).allow_nil }
    end
  end
end
