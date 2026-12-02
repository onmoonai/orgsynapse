require "test_helper"

class RetrievalContextTest < ActiveSupport::TestCase
  setup do
    @tenant = create_tenant!
    @contoso = create_party!(tenant: @tenant, name: "Contoso Field Services")
    create_sales_invoice!(tenant: @tenant, party: @contoso, amount_cents: 125_000, reference: "INV-1041")
    create_party!(tenant: @tenant, name: "Northwind Supplies", roles: %w[vendor])
  end

  test "context includes a summary of the company" do
    context = Retrieval::ContextBuilder.new(@tenant).build("anything")
    assert_equal 2, context["summary"]["organizations"]
    assert_equal "£1,250.00", context["summary"]["open_receivables"]
  end

  test "context surfaces the parties the question is about" do
    context = Retrieval::ContextBuilder.new(@tenant).build("What do we know about Contoso?")
    assert_equal [ "Contoso Field Services" ], context["parties"].map { |p| p["name"] }
    assert context["parties"].first["sources"].include?("xero")
  end

  test "fake provider answers from the context offline" do
    context = Retrieval::ContextBuilder.new(@tenant).build("Tell me about Contoso")
    answer = Llm.answer(prompt: "Tell me about Contoso", context:)

    assert_includes answer, "Contoso Field Services"
    assert_match /open receivables/i, answer
  end
end
