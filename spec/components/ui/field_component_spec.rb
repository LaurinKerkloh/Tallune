RSpec.describe Ui::FieldComponent do
  let(:user) do
    User.new.tap do |user|
      user.errors.add(:email_address, :blank)
      user.errors.add(:email_address, :invalid)
    end
  end

  def email_field(**attributes)
    render_in_view_context(user, attributes) do |user, attributes|
      ui_form_with(model: user, url: "/users") { |form| form.email_field :email_address, label: "Email address", **attributes }
    end
  end

  it "renders every error message of the attribute", :aggregate_failures do
    rendered = email_field

    expect(rendered).to have_css("#user_email_address_errors p", count: 2)
    expect(rendered).to have_css("#user_email_address_errors", text: "Email address can't be blank")
    expect(rendered).to have_css("#user_email_address_errors", text: "Email address is invalid")
  end

  it "links the label and the errors to a custom input id", :aggregate_failures do
    rendered = email_field(id: "login_email")

    expect(rendered).to have_field("Email address", id: "login_email")
    expect(rendered).to have_css("input#login_email[aria-describedby='login_email_errors']")
    expect(rendered).to have_css("#login_email_errors", text: "Email address is invalid")
  end

  it "keeps the error attributes next to the caller's aria attributes" do
    expect(email_field(aria: {label: "Email"})).to have_css("input[aria-label='Email'][aria-invalid='true']")
  end

  it "groups the label with the input, apart from the errors", :aggregate_failures do
    rendered = email_field

    expect(rendered).to have_css("div.group.relative > input#user_email_address + label[for='user_email_address']")
    expect(rendered).to have_css("div.group + #user_email_address_errors")
  end
end
