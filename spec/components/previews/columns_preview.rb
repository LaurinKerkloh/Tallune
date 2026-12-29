class ColumnsPreview < ViewComponent::Preview
  def default
    render(Ui::ColumnsComponent.new) do |columns|
      columns.with_main { "Main column" }
      columns.with_aside { "Aside" }
    end
  end
end
