RSpec.describe Ui::ListComponent do
  it "renders its items in a list with the given attributes" do
    rendered = render_inline(described_class.new(id: "people", class: "mt-4")) { "<li>REWE</li>".html_safe }

    expect(rendered).to have_css("ul#people.divide-y.rounded-lg.mt-4 > li", exact_text: "REWE")
  end
end
