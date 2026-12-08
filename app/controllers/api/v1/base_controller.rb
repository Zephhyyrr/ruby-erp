module Api
  module V1
    class BaseController < ApplicationController
      rescue_from ActiveRecord::RecordNotFound do |e|
        render json: { error: "Data tidak ditemukan", detail: e.message }, status: :not_found
      end

      rescue_from ActionController::ParameterMissing do |e|
        render json: { error: "Parameter tidak lengkap", detail: e.message }, status: :bad_request
      end

      private

      def render_errors(record)
        render json: { errors: record.errors.to_hash(true) }, status: :unprocessable_content
      end

      def paginate(scope)
        per_page = params.fetch(:per_page, 25).to_i.clamp(1, 100)
        page = [ params.fetch(:page, 1).to_i, 1 ].max
        records = scope.limit(per_page).offset((page - 1) * per_page)
        meta = { page: page, per_page: per_page, total: scope.count }
        [ records, meta ]
      end
    end
  end
end
