module Api
  module V1
    class UnitsController < BaseController
      before_action :set_unit, only: %i[show update destroy]

      def index
        scope = Unit.order(:name)
        if params[:q].present?
          term = "%#{Unit.sanitize_sql_like(params[:q])}%"
          scope = scope.where("name ILIKE :t OR symbol ILIKE :t", t: term)
        end
        records, meta = paginate(scope)
        render json: { data: records, meta: meta }
      end

      def show
        render json: { data: @unit }
      end

      def create
        unit = Unit.new(unit_params)
        if unit.save
          render json: { data: unit }, status: :created
        else
          render_errors(unit)
        end
      end

      def update
        if @unit.update(unit_params)
          render json: { data: @unit }
        else
          render_errors(@unit)
        end
      end

      def destroy
        if @unit.destroy
          head :no_content
        else
          render_errors(@unit)
        end
      end

      private

      def set_unit
        @unit = Unit.find(params[:id])
      end

      def unit_params
        params.expect(unit: [ :name, :symbol ])
      end
    end
  end
end
