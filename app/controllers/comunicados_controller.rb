class ComunicadosController < ApplicationController
  before_action :set_comunicado, only: %i[show update destroy send_comunicado mark_as_read stats]
  before_action :set_current_guardian, only: %i[mark_as_read]

  def index
    comunicados = @current_school.comunicados.includes(:comunicado_recipients)
    render json: comunicados.map { |c| ComunicadoSerializer.new(c).as_json }, status: :ok
  end

  def show
    render json: ComunicadoSerializer.new(@comunicado).as_json, status: :ok
  end

  def create
    result = CreateComunicado.call(school: @current_school, params: comunicado_params)

    if result.success?
      render json: ComunicadoSerializer.new(result.data).as_json, status: :created
    else
      render json: { error: result.message, details: result.data }, status: :unprocessable_content
    end
  end

  def update
    result = UpdateComunicado.call(comunicado: @comunicado, params: comunicado_params)

    if result.success?
      render json: ComunicadoSerializer.new(result.data).as_json, status: :ok
    else
      render json: { error: result.message, details: result.data }, status: :unprocessable_content
    end
  end

  def destroy
    result = DestroyComunicado.call(comunicado: @comunicado)

    if result.success?
      render json: { message: result.message }, status: :ok
    else
      render json: { error: result.message }, status: :unprocessable_content
    end
  end

  def send_comunicado
    result = SendComunicado.call(comunicado: @comunicado)

    if result.success?
      render json: { message: result.message }, status: :ok
    else
      render json: { error: result.message }, status: :unprocessable_content
    end
  end

  def mark_as_read
    result = MarkAsRead.call(comunicado: @comunicado, guardian: @current_guardian)

    if result.success?
      render json: { message: result.message }, status: :ok
    else
      render json: { error: result.message }, status: :unprocessable_content
    end
  end

  def stats
    render json: ComunicadoStatisticsQuery.call(comunicado: @comunicado), status: :ok
  end

  private

  def set_comunicado
    @comunicado = @current_school.comunicados.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'Comunicado not found' }, status: :not_found
  end

  def comunicado_params
    params.expect(comunicado: [:title, :content, :attachment, { recipients: [%i[type id]] }])
  end
end
