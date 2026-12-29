RSpec.describe "layouts/application" do
  def render_layout(content = "", title: nil, path: "/", flash: {})
    controller.request.path = path
    flash.each { |key, message| controller.flash[key] = message }
    view.content_for(:title, title) if title
    render html: content, layout: "layouts/application"
    rendered
  end

  def signed_in(&) = Current.set(session: users.user.sessions.create!, &)

  it "renders the title and the content inside main", :aggregate_failures do
    rendered = render_layout("Hello", title: "Accounts")

    expect(rendered).to have_title("Accounts")
    expect(rendered).to have_css("main", text: "Hello")
  end

  it "falls back to the app's name as the title" do
    render_layout

    expect(rendered).to have_title("Tallune", exact: true)
  end

  it "hides the sign-out button when signed out" do
    rendered = render_layout(title: "Sign in")

    expect(rendered).to have_no_button("Sign out")
  end

  it "shows a sign-out button when signed in" do
    rendered = signed_in do
      render_layout(title: "Home")
    end

    expect(rendered).to have_css("aside form[action='/session'] button.text-primary", text: "Sign out")
  end

  it "links to home, the accounts and imports in the sidebar when signed in", :aggregate_failures do
    layout = signed_in { render_layout(title: "Home") }

    expect(layout).to have_css("aside.sticky nav a[href='/']", text: "Tallune")
    expect(layout).to have_css("aside nav a[href='/accounts']", text: "Accounts")
    expect(layout).to have_css("aside nav a[href='/imports']", text: "Imports")
  end

  it "shows the theme menu in the sidebar when signed in" do
    rendered = signed_in { render_layout(title: "Home") }

    expect(rendered).to have_css("aside.bg-shell button[aria-label='Theme']")
  end

  it "follows the system preference with the default accent without a chosen theme", :aggregate_failures do
    rendered = render_layout(title: "Sign in")

    expect(rendered).to have_css("html[data-accent='mauve']", visible: :all)
    expect(rendered).to have_no_css("html[data-flavour]", visible: :all)
  end

  it "highlights the section of the current page", :aggregate_failures do
    rendered = signed_in do
      render_layout(title: "Girokonto", path: "/accounts/1/transactions")
    end

    expect(rendered).to have_css("nav a.font-semibold[aria-current='page']", text: "Accounts")
    expect(rendered).to have_no_css("nav a.font-semibold", text: "Imports")
  end

  it "renders the content next to the sidebar, centred at a max width" do
    rendered = signed_in { render_layout("Hello", title: "Home") }

    expect(rendered).to have_css("aside + div .mx-auto.max-w-6xl main", text: "Hello")
  end

  it "hides the sidebar when signed out", :aggregate_failures do
    signed_out = render_layout(title: "Sign in")

    expect(signed_out).to have_no_css("aside", visible: :all)
    expect(signed_out).to have_no_link("Accounts")
    expect(signed_out).to have_no_link("Imports")
  end

  it "renders notice and alert flashes as success and error alerts", :aggregate_failures do
    rendered = render_layout(title: "Home", flash: {notice: "Saved", alert: "Failed"})

    expect(rendered).to have_css("[role='status'].text-success", text: "Saved")
    expect(rendered).to have_css("[role='alert'].text-danger", text: "Failed")
  end

  it "renders info and warning flashes as alerts of the same kind", :aggregate_failures do
    rendered = render_layout(title: "Home", flash: {info: "FYI", warning: "Careful"})

    expect(rendered).to have_css("[role='status'].text-info", text: "FYI")
    expect(rendered).to have_css("[role='alert'].text-warning", text: "Careful")
  end

  it "ignores other flash keys" do
    rendered = render_layout(title: "Home", flash: {other: "Hidden"})

    expect(rendered).to have_no_text("Hidden")
  end
end
