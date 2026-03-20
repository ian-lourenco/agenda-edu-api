require 'rails_helper'

RSpec.describe Student, type: :model do
  describe 'associations' do
    it { is_expected.to have_many(:student_turmas).dependent(:destroy) }
    it { is_expected.to have_many(:turmas).through(:student_turmas) }
    it { is_expected.to have_many(:student_guardians).dependent(:destroy) }
    it { is_expected.to have_many(:guardians).through(:student_guardians) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }

    describe 'uniqueness' do
      subject { create(:student) }

      it { is_expected.to validate_uniqueness_of(:email).allow_nil }
    end
  end
end
