RSpec.describe ApplicationHelper do
  describe "#amount" do
    it "formats a negative amount in German notation" do
      expect(helper.amount(BigDecimal("-6.9"))).to have_css("span.whitespace-nowrap.tabular-nums", exact_text: "-6,90 €")
    end

    it "groups thousands with dots" do
      expect(helper.amount(BigDecimal("1616.35"))).to have_css("span", exact_text: "1.616,35 €")
    end
  end

  describe "#icon" do
    it "renders a Lucide icon as an inline SVG in the current text colour" do
      expect(helper.icon("palette")).to have_css("svg.size-5[stroke='currentColor'][aria-hidden='true'] path", visible: :all)
    end

    it "adds extra classes and attributes to its own" do
      expect(helper.icon("palette", class: "text-primary", data: {test: "icon"}))
        .to have_css("svg.size-5.text-primary[data-test='icon']", visible: :all)
    end
  end
end
