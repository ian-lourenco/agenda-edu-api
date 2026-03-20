require 'rails_helper'

RSpec.describe Turma, type: :model do
  describe 'associations' do
    it { is_expected.to belong_to(:school) }
    it { is_expected.to have_many(:student_turmas).dependent(:destroy) }
    it { is_expected.to have_many(:students).through(:student_turmas) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:code) }

    describe 'uniqueness' do
      subject { create(:turma) }

      it { is_expected.to validate_uniqueness_of(:code).scoped_to(:school_id) }
    end
  end
end
