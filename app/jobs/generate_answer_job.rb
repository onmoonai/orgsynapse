# Builds grounded context for a user question, calls the LLM adapter, and
# saves the assistant answer with citations back to source systems.
class GenerateAnswerJob < ApplicationJob
  queue_as :default

  def perform(message)
    tenant = message.conversation.tenant
    question = message.content

    context = Retrieval::ContextBuilder.new(tenant).build(question)
    answer = Llm.answer(prompt: question, context:)

    tenant.with do
      Message.create!(
        conversation: message.conversation,
        role: "assistant",
        content: answer,
        citations: context["parties"].to_a.map { |p|
          { "name" => p["name"], "sources" => p["sources"] }
        }
      )
    end
  rescue Llm::Error => e
    message.conversation.messages.create!(role: "assistant", content: "The AI provider failed: #{e.message}")
  end
end
