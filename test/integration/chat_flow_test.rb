require "test_helper"

class ChatFlowTest < ActionDispatch::IntegrationTest
  setup do
    @tenant = create_tenant!(name: "Acme Flow Ltd")
    @user = create_user!(tenant: @tenant, email: "flow@example.com")
    @party = create_party!(tenant: @tenant, name: "Contoso")
    create_sales_invoice!(tenant: @tenant, party: @party, amount_cents: 99_000, reference: "INV-9")

    post sign_in_path, params: { email: @user.email, password: "secret123" }
    follow_redirect!
  end

  test "dashboard renders company KPIs" do
    get root_path
    assert_response :success
    assert_select ".kpi-value", text: /£990\.00/
  end

  test "asking a question produces a grounded assistant answer" do
    conversation = Tenant.with(@tenant) { Conversation.create!(user: @user, title: "Contoso check") }

    assert_enqueued_with(job: GenerateAnswerJob) do
      post conversation_messages_path(conversation), params: { message: { content: "What do we know about Contoso?" } }
    end
    assert_redirected_to conversation_path(conversation)

    # Run the job inline, then the answer appears in the thread with citations.
    message = Tenant.with(@tenant) { conversation.messages.where(role: "user").last }
    GenerateAnswerJob.perform_now(message)

    get conversation_path(conversation)
    assert_select ".message-assistant .message-body", text: /Contoso/
    assert_select ".citations .badge", text: /Contoso.*xero/
  end

  test "a user cannot see another tenant's conversations" do
    other_tenant = create_tenant!(name: "Other Co")
    Tenant.with(other_tenant) { Conversation.create!(user: nil, title: "Secret") }

    conversation = Tenant.with(@tenant) { Conversation.create!(user: @user, title: "Mine") }
    get conversation_path(conversation)
    assert_response :success

    Tenant.with(other_tenant) do
      foreign = Conversation.first
      get conversation_path(foreign)
      assert_response :not_found
    end
  end

  test "sign out returns to the sign-in page" do
    delete sign_out_path
    follow_redirect!
    assert_response :success
  end
end
