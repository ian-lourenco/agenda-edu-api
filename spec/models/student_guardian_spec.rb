require 'rails_helper'

RSpec.describe StudentGuardian, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:student) }
    it { is_expected.to belong_to(:guardian) }
  end

  describe 'validations' do
    describe 'uniqueness' do
      subject { create(:student_guardian) }

      it { is_expected.to validate_uniqueness_of(:student_id).scoped_to(:guardian_id) }
    end
  end
end
