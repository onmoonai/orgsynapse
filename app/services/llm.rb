# All model calls go through one adapter (see plan: cloud APIs first,
# self-hosted as premium tier later). Providers are selected per environment
# via LLM_PROVIDER and can be swapped without touching call sites.
module Llm
  class Error < StandardError; end

  PROVIDERS = {
    "openai" => "Llm::Providers::OpenAi",
    "fake"   => "Llm::Providers::Fake"
  }.freeze

  def self.provider
    name = ENV.fetch("LLM_PROVIDER") { ENV["OPENAI_API_KEY"] ? "openai" : "fake" }
    PROVIDERS.fetch(name.downcase).constantize.new
  end

  # Public entry point: prompt + optional grounded context → answer text.
  def self.answer(prompt:, context: nil)
    provider.answer(prompt:, context:)
  end

  class Base
    def answer(prompt:, context: nil)
      raise NotImplementedError
    end

    protected

    def system_prompt
      <<~PROMPT
        You are orgsynapse, a company brain assistant. You answer questions about the
        company using ONLY the JSON context provided. Cite figures exactly as given.
        If the context does not contain the answer, say what data would be needed.
        Never invent companies, people, amounts or dates.
      PROMPT
    end
  end
end
