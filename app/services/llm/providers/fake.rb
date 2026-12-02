module Llm
  module Providers
    # Offline provider for development and tests: produces a deterministic
    # summary from the context so the whole chat pipeline runs without keys.
    class Fake < Llm::Base
      def answer(prompt:, context: nil)
        return "No company context was found for this question." if context.blank?

        lines = [ "Based on the company data (fake provider — set OPENAI_API_KEY for real answers):" ]
        context.each do |key, value|
          case key
          when "parties" then lines << "• #{value.size} matching parties: #{value.map { |p| p["name"] }.join(", ")}"
          when "summary" then value.each { |k, v| lines << "• #{k.humanize}: #{v}" }
          end
        end
        lines.join("\n")
      end
    end
  end
end
