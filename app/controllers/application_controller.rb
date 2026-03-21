class ApplicationController < ActionController::API
  before_action :set_current_school

  private

  def set_current_school
    school_id = request.headers['X-School-Id']
    @current_school = School.find_by(id: school_id)

    render json: { error: 'School not found' }, status: :not_found unless @current_school
  end

  def set_current_guardian
    guardian_id = request.headers['X-Guardian-Id']
    @current_guardian = Guardian.find_by(id: guardian_id)

    render json: { error: 'Guardian not found' }, status: :not_found unless @current_guardian
  end
end
