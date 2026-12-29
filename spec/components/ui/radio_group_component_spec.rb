RSpec.describe Ui::RadioGroupComponent do
  def radio_group(direction: nil, **attributes)
    filter = Transaction::Filter.new(direction:)
    choices = [["All", ""], ["Income", "income"], ["Spending", "spending"]]
    render_in_view_context do
      ui_form_with(model: filter, scope: "", url: "/x") do |form|
        form.radio_group :direction, choices, label: "Direction", **attributes
      end
    end
  end

  it "renders a labelled group with a radio per choice", :aggregate_failures do
    rendered = radio_group

    expect(rendered).to have_css("fieldset legend", text: "Direction")
    expect(rendered).to have_field("Income", type: "radio", visible: :all)
    expect(rendered).to have_css("input[type='radio'][name='direction']", count: 3, visible: :all)
  end

  it "checks the choice matching the model's value, or the blank one without a value", :aggregate_failures do
    expect(radio_group).to have_checked_field("All", visible: :all)
    expect(radio_group(direction: "spending")).to have_checked_field("Spending", visible: :all)
  end

  it "passes extra attributes to every radio" do
    expect(radio_group(data: {test: "x"})).to have_css("input[type='radio'].sr-only[data-test='x']", count: 3, visible: :all)
  end
end
