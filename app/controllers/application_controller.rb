class ApplicationController < ActionController::API
  before_action :set_current_school

  private

  def set_current_school
    school_id = request.headers['X-School-Id']
    @current_school = School.find_by(id: school_id)

    render json: { error: 'School not found' }, status: :not_found unless @current_school
  end
end
