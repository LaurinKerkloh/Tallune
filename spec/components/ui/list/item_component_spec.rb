RSpec.describe Ui::List::ItemComponent do
  it "pads whatever content it is given" do
    expect(render_inline(described_class.new) { "REWE" }).to have_css("li > div.px-4.py-3", exact_text: "REWE")
  end

  it "is no link without an href" do
    expect(render_inline(described_class.new) { "REWE" }).to have_no_link
  end

  it "links the whole item when given an href" do
    rendered = render_inline(described_class.new(href: "/imports/1")) { "export.csv" }

    expect(rendered).to have_css("li > a.block.px-4.py-3[href='/imports/1'].hover\\:bg-border\\/40", exact_text: "export.csv")
  end

  it "passes further attributes on, e.g. to open the link in a frame" do
    rendered = render_inline(described_class.new(href: "/transactions/1", data: {turbo_frame: "details"})) { "REWE" }

    expect(rendered).to have_css("a[href='/transactions/1'][data-turbo-frame='details']")
  end
end
