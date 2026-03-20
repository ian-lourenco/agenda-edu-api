require 'rails_helper'

RSpec.describe StudentTurma, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:student) }
    it { is_expected.to belong_to(:turma) }
  end

  describe 'validations' do
    describe 'uniqueness' do
      subject { create(:student_turma) }

      it { is_expected.to validate_uniqueness_of(:student_id).scoped_to(:turma_id) }
    end
  end
end
