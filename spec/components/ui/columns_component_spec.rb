RSpec.describe Ui::ColumnsComponent do
  context "with both columns" do
    let(:rendered) do
      render_inline(described_class.new) do |columns|
        columns.with_main { "List" }
        columns.with_aside { "Filters" }
      end
    end

    it "renders the main column before the aside", :aggregate_failures do
      expect(rendered).to have_css(".grid > div:first-child", exact_text: "List")
      expect(rendered).to have_css(".grid > aside", exact_text: "Filters")
    end
  end

  it "keeps an empty aside so the main column keeps its width" do
    rendered = render_inline(described_class.new) { |columns| columns.with_main { "List" } }

    expect(rendered).to have_css(".grid > aside", visible: :all)
  end
end
