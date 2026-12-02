class AddCredentialsToConnectors < ActiveRecord::Migration[8.1]
  def change
    # Encrypted-at-rest vault for API keys, tokens, uploaded CSV payloads, etc.
    add_column :connectors, :credentials_json, :text
  end
end
