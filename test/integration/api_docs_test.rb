require "test_helper"

class ApiDocsTest < ActionDispatch::IntegrationTest
  SPEC_PATH = Rails.public_path.join("api-docs/openapi.yaml")

  def spec
    @spec ||= YAML.safe_load_file(SPEC_PATH)
  end

  def api_routes
    Rails.application.routes.routes.filter_map do |route|
      path = route.path.spec.to_s.delete_suffix("(.:format)")
      next unless path.start_with?("/api/v1/")

      [ route.verb.downcase, path.delete_prefix("/api/v1").gsub(/:(\w+)/, '{\1}') ]
    end.uniq
  end

  test "semua route api v1 terdokumentasi" do
    missing = api_routes.reject { |verb, path| spec.dig("paths", path, verb) }

    assert_empty missing, "Route belum ada di openapi.yaml: #{missing.inspect}"
  end

  test "semua path di dokumentasi benar-benar ada" do
    documented = spec["paths"].flat_map do |path, ops|
      ops.keys.excluding("parameters").map { |verb| [ verb, path ] }
    end

    assert_empty documented - api_routes
  end

  test "halaman swagger bisa dibuka" do
    get "/api-docs/index.html"
    assert_response :success

    get "/api-docs/openapi.yaml"
    assert_response :success
  end

  test "halaman utama diarahkan ke swagger" do
    get "/"
    assert_redirected_to "/api-docs/index.html"
  end
end
