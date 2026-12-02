require "net/http"
require "json"

module Llm
  module Providers
    # Cloud provider tier. Per the plan, self-hosted (vLLM/OpenAI-compatible)
    # becomes a premium per-client option later — it can reuse this class with
    # a different base URL.
    class OpenAi < Llm::Base
      def initialize(api_key: ENV["OPENAI_API_KEY"], model: ENV.fetch("LLM_MODEL") { "gpt-4o-mini" })
        raise Llm::Error, "OPENAI_API_KEY is not set" if api_key.blank?

        @api_key = api_key
        @model = model
      end

      def answer(prompt:, context: nil)
        response = Net::HTTP.post(
          URI("https://api.openai.com/v1/chat/completions"),
          payload(prompt, context).to_json,
          "Content-Type" => "application/json",
          "Authorization" => "Bearer #{@api_key}"
        )

        raise Llm::Error, "OpenAI HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

        JSON.parse(response.body).dig("choices", 0, "message", "content").to_s
      rescue Net::OpenTimeout, Net::ReadTimeout, JSON::ParserError => e
        raise Llm::Error, e.message
      end

      private

      def payload(prompt, context)
        {
          model: @model,
          messages: [
            { role: "system", content: system_prompt },
            { role: "user", content: context.present? ?
                "Company context (JSON):\n#{JSON.pretty_generate(context)}\n\nQuestion: #{prompt}" :
                prompt }
          ]
        }
      end
    end
  end
end
