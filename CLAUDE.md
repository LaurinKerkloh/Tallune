# Tallune

Personal finance app: import bank CSV exports (DKB for now), categorise transactions by rules, and analyse income and spending. Single user, self-hosted.

## Stack

- Ruby 3.4.13, Rails 8.1, SQLite
- Hotwire (Turbo + Stimulus), importmap, Tailwind
- ERB views compiled by ReActionView (Herb), ViewComponent for generic UI, Oaken for fixtures and seeds
- RSpec with Capybara and Selenium (headless Chrome) for tests
- Standard for linting Ruby, run through RuboCop; Herb for linting and formatting templates (npm packages, needs Node in development and CI only)
- Solid Queue, Solid Cache, Solid Cable
- Kamal for deployment

## Commands

- `bin/setup` – install dependencies and prepare the database
- `bin/dev` – run the app with the Tailwind watcher
- `bundle exec rspec [path:line]` – run specs
- `bin/rubocop [-a]` – lint with Standard (and autocorrect)
- `bundle exec herb lint app spec` – lint the templates; fix offences instead of disabling rules
- `bundle exec herb format [--check] app spec` – format the templates (or only check)
- `bin/ci` – full local CI, steps in `config/ci.rb`

## Workflow

- Issues live in `LaurinKerkloh/Tallune`, grouped by milestones per phase.
- Labels: `needs-plan` → `planned`, plus `feature` / `infra` / `workflow`.
- Flow: `/create-issue` → `/plan-issue` → `/implement-issue` → user merges → `/cleanup`
- Each implementation runs in its own worktree, created with devtools' `wt new -i <n>` (`~/code/Tallune/<worktree>`); `bindev` runs a checkout's server. Config in `.devtools/devtools.yml`.

## Rules

- English everywhere: docs, issues, PRs, commits, code.
- No implementation without the `planned` label and an approved plan in the issue.
- TDD: write the failing test first.
- The repo is public: never commit real bank exports or personal data.

## Code conventions

- Comments only for the non-obvious why, never restating the code. This includes config files.
- Controllers stay minimal: read params, call one model method, then render or redirect on its result (e.g. `persisted?`). Parsing, rescuing domain errors and turning them into `errors`, and multi-step logic belong in the model (see `Import.from_file`).
- Errors are added and raised as i18n keys (`errors.add(:file, :nothing_new, filename:)`, `raise InvalidFile.new(:unknown_status, ...)`), with the English text in `config/locales/en.yml`, so model code doesn't carry full sentences. Notices and other UI text can stay plain strings for now.
- Views are ERB. Controllers assign instance variables and render implicitly; partials declare strict locals and don't read instance variables.
- Generic UI is a ViewComponent under `Component` in `app/components/component`, named without a suffix (`Component::Alert`), with its template beside it. App-specific pieces are partials, small inline ones (`amount`, `icon`) are helpers.
- Components merge only `class` with their own and pass other attributes through.
- Pages set their title with `content_for :title`.
- DOM and frame ids are plain strings in the templates.
- Space ERB outputs with `gap`, not `space-*`, and don't use `peer-*` across them: Herb's debug mode wraps outputs in spans in development.
- Tailwind as plain class strings.
- Build forms with `ui_form_with`, which uses `Component::FormBuilder`, and buttons, links and alerts from `Component::Button`, `Component::Link` and `Component::Alert`. Previews live in `spec/components/previews`, with an ERB file beside them when they need more than one component, and are served by Lookbook at `/lookbook`.
- Colours only through the theme tokens in `app/assets/tailwind/application.css` (`bg-primary`, `text-muted`, …), never raw palette classes.
- Seeds live in `db/seeds` (Oaken); env-specific ones go in `db/seeds/development` and `db/seeds/test`. Only the identifiers listed in `db/seeds.rb` (`Oaken.seed :accounts, ...`) are loaded, plus `setup`. Specs use the same seeds.
