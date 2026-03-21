require 'rails_helper'

RSpec.describe 'Comunicados', type: :request do
  let(:school) { create(:school) }
  let(:headers) { { 'X-School-Id' => school.id } }

  describe 'GET /comunicados' do
    before { create(:comunicado, school: school) }

    context 'with valid school header' do
      it 'returns ok status' do
        get '/comunicados', headers: headers
        expect(response).to have_http_status(:ok)
      end

      it 'returns the school comunicados' do
        get '/comunicados', headers: headers
        expect(response.parsed_body.length).to eq(1)
      end

      it 'does not return other schools comunicados' do
        create(:comunicado, school: create(:school))
        get '/comunicados', headers: headers
        expect(response.parsed_body.length).to eq(1)
      end
    end

    context 'without school header' do
      it 'returns not found status' do
        get '/comunicados'
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe 'GET /comunicados/:id' do
    let(:comunicado) { create(:comunicado, school: school) }

    it 'returns ok status' do
      get "/comunicados/#{comunicado.id}", headers: headers
      expect(response).to have_http_status(:ok)
    end

    it 'returns the comunicado data' do
      get "/comunicados/#{comunicado.id}", headers: headers
      expect(response.parsed_body['title']).to eq(comunicado.title)
    end

    context 'when comunicado belongs to another school' do
      let(:other_comunicado) { create(:comunicado, school: create(:school)) }

      it 'returns not found status' do
        get "/comunicados/#{other_comunicado.id}", headers: headers
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe 'POST /comunicados' do
    let(:turma) { create(:turma, school: school) }
    let(:valid_params) do
      {
        comunicado: {
          title: 'Reunião de pais',
          content: 'Detalhes da reunião',
          recipients: [{ type: 'Turma', id: turma.id }]
        }
      }
    end

    context 'with valid params' do
      it 'returns created status' do
        post '/comunicados', params: valid_params, headers: headers, as: :json
        expect(response).to have_http_status(:created)
      end

      it 'creates a comunicado' do
        expect { post '/comunicados', params: valid_params, headers: headers, as: :json }
          .to change(Comunicado, :count).by(1)
      end
    end

    context 'with invalid params' do
      let(:invalid_params) { { comunicado: { title: '', content: '' } } }

      it 'returns unprocessable entity status' do
        post '/comunicados', params: invalid_params, headers: headers, as: :json
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'does not create a comunicado' do
        expect { post '/comunicados', params: invalid_params, headers: headers, as: :json }
          .not_to change(Comunicado, :count)
      end
    end
  end

  describe 'PATCH /comunicados/:id' do
    let(:comunicado) { create(:comunicado, school: school) }
    let(:valid_params) { { comunicado: { title: 'Updated title' } } }

    context 'when comunicado is draft' do
      it 'returns ok status' do
        patch "/comunicados/#{comunicado.id}", params: valid_params, headers: headers, as: :json
        expect(response).to have_http_status(:ok)
      end

      it 'updates the comunicado' do
        patch "/comunicados/#{comunicado.id}", params: valid_params, headers: headers, as: :json
        expect(comunicado.reload.title).to eq('Updated title')
      end
    end

    context 'when comunicado is sent' do
      let(:comunicado) { create(:comunicado, school: school, status: :sent) }

      it 'returns unprocessable entity status' do
        patch "/comunicados/#{comunicado.id}", params: valid_params, headers: headers, as: :json
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when comunicado does not belong to the school' do
      let(:other_comunicado) { create(:comunicado, school: create(:school)) }

      it 'returns not found status' do
        patch "/comunicados/#{other_comunicado.id}", params: valid_params, headers: headers, as: :json
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe 'POST /comunicados/:id/send' do
    let(:comunicado) { create(:comunicado, school: school) }

    context 'when comunicado is draft' do
      it 'returns ok status' do
        post "/comunicados/#{comunicado.id}/send", headers: headers
        expect(response).to have_http_status(:ok)
      end

      it 'changes status to sent' do
        post "/comunicados/#{comunicado.id}/send", headers: headers
        expect(comunicado.reload.status).to eq('sent')
      end

      it 'enqueues ProcessDeliveriesJob' do
        expect { post "/comunicados/#{comunicado.id}/send", headers: headers }
          .to have_enqueued_job(ProcessDeliveriesJob)
      end
    end

    context 'when comunicado is already sent' do
      let(:comunicado) { create(:comunicado, school: school, status: :sent) }

      it 'returns unprocessable content status' do
        post "/comunicados/#{comunicado.id}/send", headers: headers
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when comunicado does not belong to the school' do
      let(:other_comunicado) { create(:comunicado, school: create(:school)) }

      it 'returns not found status' do
        post "/comunicados/#{other_comunicado.id}/send", headers: headers
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe 'POST /comunicados/:id/read' do
    let(:comunicado) { create(:comunicado, school: school, status: :sent) }
    let(:guardian) { create(:guardian) }
    let(:read_headers) { headers.merge('X-Guardian-Id' => guardian.id) }

    context 'when delivery exists' do
      before { create(:delivery, comunicado: comunicado, guardian: guardian) }

      it 'returns ok status' do
        post "/comunicados/#{comunicado.id}/read", headers: read_headers
        expect(response).to have_http_status(:ok)
      end

      it 'marks the delivery as read' do
        post "/comunicados/#{comunicado.id}/read", headers: read_headers
        expect(Delivery.find_by(comunicado: comunicado, guardian: guardian).read_at).not_to be_nil
      end
    end

    context 'when no delivery exists for the guardian' do
      it 'returns unprocessable content status' do
        post "/comunicados/#{comunicado.id}/read", headers: read_headers
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'without guardian header' do
      it 'returns not found status' do
        post "/comunicados/#{comunicado.id}/read", headers: headers
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe 'GET /comunicados/:id/stats' do
    let(:comunicado) { create(:comunicado, school: school, status: :sent) }

    it 'returns ok status' do
      get "/comunicados/#{comunicado.id}/stats", headers: headers
      expect(response).to have_http_status(:ok)
    end

    it 'returns the expected statistics shape' do
      get "/comunicados/#{comunicado.id}/stats", headers: headers
      body = response.parsed_body
      expect(body.keys).to match_array(%w[total read unread read_percentage])
    end

    context 'with read and unread deliveries' do
      let(:guardians) { create_list(:guardian, 3) }

      before do
        create(:delivery, comunicado: comunicado, guardian: guardians[0], read_at: Time.current)
        create(:delivery, comunicado: comunicado, guardian: guardians[1])
        create(:delivery, comunicado: comunicado, guardian: guardians[2])
      end

      it {
        get "/comunicados/#{comunicado.id}/stats", headers: headers
        expect(response.parsed_body['total']).to eq(3)
      }

      it {
        get "/comunicados/#{comunicado.id}/stats", headers: headers
        expect(response.parsed_body['read']).to eq(1)
      }

      it {
        get "/comunicados/#{comunicado.id}/stats", headers: headers
        expect(response.parsed_body['unread']).to eq(2)
      }
    end
  end

  describe 'DELETE /comunicados/:id' do
    let!(:comunicado) { create(:comunicado, school: school) }

    it 'returns ok status' do
      delete "/comunicados/#{comunicado.id}", headers: headers
      expect(response).to have_http_status(:ok)
    end

    it 'destroys the comunicado' do
      expect { delete "/comunicados/#{comunicado.id}", headers: headers }
        .to change(Comunicado, :count).by(-1)
    end

    context 'when comunicado does not belong to the school' do
      let(:other_comunicado) { create(:comunicado, school: create(:school)) }

      it 'returns not found status' do
        delete "/comunicados/#{other_comunicado.id}", headers: headers
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
