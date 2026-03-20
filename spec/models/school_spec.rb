require 'rails_helper'

RSpec.describe School, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:turmas).dependent(:destroy) }
    it { is_expected.to have_many(:student_turmas).through(:turmas) }
    it { is_expected.to have_many(:students).through(:student_turmas) }
    it { is_expected.to have_many(:student_guardians).through(:students) }
    it { is_expected.to have_many(:guardians).through(:student_guardians) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:code) }

    describe 'uniqueness' do
      subject { create(:school) }

      it { is_expected.to validate_uniqueness_of(:code) }
    end
  end
end
