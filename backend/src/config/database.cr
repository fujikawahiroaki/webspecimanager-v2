require "db"
require "postgis"
require "uri"

module App
  module Config
    CONNECTION_URL = begin
      # 環境変数がなければ起動させない (Fail Fast)
      unless raw_url = ENV["DATABASE_URL"]?
        abort "ERROR: DATABASE_URL environment variable is missing."
      end

      # URLをパースしてパラメータを調整可能にする
      uri = URI.parse(raw_url)
      params = HTTP::Params.parse(uri.query || "")

      # 個別の環境変数が設定されていれば、URLパラメータを上書きする
      # (設定がない場合はライブラリのデフォルト値、またはDATABASE_URL内の記述に従う)
      params["max_pool_size"] = ENV["DB_POOL_SIZE"] if ENV.has_key?("DB_POOL_SIZE")
      params["initial_pool_size"] = ENV["DB_INITIAL_POOL_SIZE"] if ENV.has_key?("DB_INITIAL_POOL_SIZE")
      params["checkout_timeout"] = ENV["DB_CHECKOUT_TIMEOUT"] if ENV.has_key?("DB_CHECKOUT_TIMEOUT")
      params["retry_attempts"] = ENV["DB_RETRY_ATTEMPTS"] if ENV.has_key?("DB_RETRY_ATTEMPTS")
      params["sslmode"] = ENV["DB_SSL_MODE"] if ENV.has_key?("DB_SSL_MODE")

      # 再構築
      uri.query = params.to_s
      uri.to_s
    end

    POOL = DB.open(CONNECTION_URL)
  end
end
