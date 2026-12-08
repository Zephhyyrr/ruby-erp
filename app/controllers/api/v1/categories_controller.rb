module Api
  module V1
    class CategoriesController < BaseController
      before_action :set_category, only: %i[show update destroy]

      def index
        scope = Category.order(:name)
        scope = scope.where("name ILIKE ?", "%#{Category.sanitize_sql_like(params[:q])}%") if params[:q].present?
        records, meta = paginate(scope)
        render json: { data: records, meta: meta }
      end

      def show
        render json: { data: @category }
      end

      def create
        category = Category.new(category_params)
        if category.save
          render json: { data: category }, status: :created
        else
          render_errors(category)
        end
      end

      def update
        if @category.update(category_params)
          render json: { data: @category }
        else
          render_errors(@category)
        end
      end

      def destroy
        if @category.destroy
          head :no_content
        else
          render_errors(@category)
        end
      end

      private

      def set_category
        @category = Category.find(params[:id])
      end

      def category_params
        params.expect(category: [ :name ])
      end
    end
  end
end
