RSpec.describe Ui::LinkComponent do
  it "renders a primary link with extra attributes" do
    rendered = render_inline(described_class.new(href: "/passwords/new", data: {turbo_frame: "_top"})) { "Forgot password?" }

    expect(rendered).to have_css("a[href='/passwords/new'][data-turbo-frame='_top'].text-primary", text: "Forgot password?")
  end

  it "adds extra classes to its own" do
    rendered = render_inline(described_class.new(href: "/", class: "text-sm")) { "Home" }

    expect(rendered).to have_css("a.text-primary.text-sm", text: "Home")
  end
end
