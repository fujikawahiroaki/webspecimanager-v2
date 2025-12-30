require "micrate"
require "pg"
require "./config/database"

# Micrateの設定
Micrate::DB.connection_url = App::Config::CONNECTION_URL

Micrate::Cli.run
