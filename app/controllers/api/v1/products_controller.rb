module Api
  module V1
    class ProductsController < BaseController
      before_action :set_product, only: %i[show update destroy]

      def index
        scope = Product.includes(:category, :unit).order(:name)

        if params[:q].present?
          term = "%#{Product.sanitize_sql_like(params[:q])}%"
          scope = scope.where("products.name ILIKE :t OR products.sku ILIKE :t OR products.barcode ILIKE :t", t: term)
        end
        scope = scope.where(category_id: params[:category_id]) if params[:category_id].present?
        scope = scope.where(unit_id: params[:unit_id]) if params[:unit_id].present?
        scope = scope.where(active: ActiveModel::Type::Boolean.new.cast(params[:active])) if params.key?(:active)

        records, meta = paginate(scope)
        render json: { data: records.map { |p| product_json(p) }, meta: meta }
      end

      def show
        render json: { data: product_json(@product) }
      end

      def create
        product = Product.new(product_params)
        if product.save
          render json: { data: product_json(product) }, status: :created
        else
          render_errors(product)
        end
      end

      def update
        if @product.update(product_params)
          render json: { data: product_json(@product) }
        else
          render_errors(@product)
        end
      end

      def destroy
        @product.destroy
        head :no_content
      end

      private

      def set_product
        @product = Product.includes(:category, :unit).find(params[:id])
      end

      def product_params
        params.expect(product: [
          :sku, :name, :barcode, :description,
          :category_id, :unit_id,
          :selling_price, :tax_rate, :active, :track_inventory
        ])
      end

      def product_json(product)
        product.as_json.merge(
          "category" => product.category.as_json(only: %i[id name]),
          "unit" => product.unit.as_json(only: %i[id name symbol])
        )
      end
    end
  end
end
