# frozen_string_literal: true

require "test_helper"
require "yaml"

class RecordingStudioInternationalizationTest < Minitest::Test
  def test_version_matches_release
    assert_equal "0.4.0", ::RecordingStudioInternationalization::VERSION

    root_lock = File.read(File.expand_path("../Gemfile.lock", __dir__))
    dummy_lock = File.read(File.expand_path("dummy/Gemfile.lock", __dir__))

    assert_includes root_lock, "    rails (8.1.4.1)"
    assert_includes dummy_lock, "    rails (8.1.4.1)"
    assert_includes root_lock, "    rack (3.2.9)"
    assert_includes dummy_lock, "    rack (3.2.9)"
    assert_includes root_lock, "    nokogiri (1.20.0-x86_64-linux-gnu)"
    assert_includes root_lock, "    loofah (2.25.3)"
    assert_includes root_lock, "    rails-html-sanitizer (1.7.2)"
    assert_includes root_lock, "    puma (8.2.1)"
    assert_includes dummy_lock, "    puma (8.2.1)"
    assert_includes root_lock, "  puma (>= 8.0.3)"
    assert_includes dummy_lock, "  puma (>= 8.0.3)"
    assert_includes dummy_lock, "    net-ssh (7.3.10)"
    assert_includes dummy_lock, "    msgpack (1.8.7)"
  end

  def test_engine_exists
    assert_kind_of Class, ::RecordingStudioInternationalization::Engine
  end

  def test_packaged_english_is_only_the_selector
    locale = File.read(File.expand_path("../config/locales/en.yml", __dir__))

    assert_includes locale, "selector:"
    refute_includes locale, "presskits:"
    refute_includes locale, "messages:"

    spec = Gem::Specification.load(File.expand_path("../recording_studio_internationalization.gemspec", __dir__))
    packaged = spec.files.select { |path| path.include?("gem_locale_fixtures") }

    assert_empty packaged
  end

  def test_language_selector_partial_wires_flatpack_auto_submit
    partial = File.read(
      File.expand_path("../app/views/recording_studio_internationalization/locales/_selector.html.erb", __dir__)
    )

    assert_includes partial, 'data: { turbo: false, controller: "flat-pack--auto-submit" }'
    assert_includes partial, 'data: { action: "change->flat-pack--auto-submit#submitNow" }'
    assert_includes partial, "<noscript>"
    assert_includes partial, 't("recording_studio.internationalization.selector.label")'
    assert_includes partial, 't("recording_studio.internationalization.selector.submit")'
    refute_match(/searchable:\s*true/, partial)
  end

  def test_gemspec_requires_recording_studio_7
    gemspec = File.read(File.expand_path("../recording_studio_internationalization.gemspec", __dir__))
    root_gemfile = File.read(File.expand_path("../Gemfile", __dir__))

    assert_includes gemspec, 'spec.add_dependency "recording_studio", ">= 7.0", "< 8.0"'
    assert_includes gemspec, 'spec.add_dependency "rails", ">= 8.1.0"'
    refute_includes gemspec, '"~> 8.1.0"'
    refute_includes gemspec, '">= 6.1"'
    refute_includes gemspec, '">= 4.2"'
    assert_includes root_gemfile, '"~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes root_gemfile, '"~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    refute_includes root_gemfile, 'tag: "v7.7.1"'
    refute_includes root_gemfile, 'tag: "v0.1.378"'
    assert_includes root_gemfile, 'gem "puma", ">= 8.0.3"'
    refute_match(/gem "puma", "8\./, root_gemfile)
    refute_includes root_gemfile, 'tag: "v6.3.0"'
    refute_includes root_gemfile, 'tag: "v4.7.0"'
  end

  def test_gemspec_leaves_the_users_gem_optional
    spec = Gem::Specification.load(File.expand_path("../recording_studio_internationalization.gemspec", __dir__))

    assert_equal %w[rails recording_studio], spec.dependencies.map(&:name).sort
  end

  def test_gemspec_excludes_cursor_config
    spec = Gem::Specification.load(File.expand_path("../recording_studio_internationalization.gemspec", __dir__))
    cursor_files = spec.files.select { |path| path == ".cursor" || path.split("/").include?(".cursor") }

    assert_empty cursor_files, "gemspec must not package .cursor/ (got #{cursor_files.inspect})"
  end

  def test_cursor_environment_is_repo_managed_without_snapshot
    path = File.expand_path("../.cursor/environment.json", __dir__)
    json = JSON.parse(File.read(path))

    assert_equal "recording-studio-gem-template", json["name"]
    assert_equal ".cursor/install.sh", json["install"]
    assert_equal ".cursor/start.sh", json["start"]
    refute json.key?("snapshot"), "snapshot pins a Personal build and skips install"
    refute json.key?("agentCanUpdateSnapshot")
  end

  def test_cursor_install_still_fetches_skills
    install_script = File.read(File.expand_path("../.cursor/install.sh", __dir__))

    assert_includes install_script, "fetch-skills.sh"
  end

  def test_dummy_gemfile_pins_sibling_github_tags
    gemfile = File.read(File.expand_path("dummy/Gemfile", __dir__))

    assert_includes gemfile, '"~> 7.17", github: "bowerbird-app/RecordingStudio", tag: "v7.17.0"'
    assert_includes gemfile, '"~> 0.70", github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.70.0"'
    assert_includes gemfile, '"~> 1.3", github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.3.4"'
    assert_includes gemfile, '"~> 0.22", github: "bowerbird-app/RecordingStudio_root_switchable", tag: "v0.22.1"'
    assert_includes gemfile, '"~> 0.11", github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.11.1"'
    assert_includes gemfile, '"~> 0.10", github: "bowerbird-app/RecordingStudio_cache", tag: "v0.10.0"'
    assert_includes gemfile, '"~> 0.5", github: "bowerbird-app/flatpack", tag: "v0.5.42"'
    assert_includes gemfile, '"~> 0.59", github: "bowerbird-app/RecordingStudio_users", tag: "v0.59.0"'
    assert_includes gemfile, '"~> 2.34", github: "bowerbird-app/RecordingStudio_admin", tag: "v2.34.1"'
    assert_includes gemfile, '"~> 0.49", github: "bowerbird-app/RecordingStudio_attachable", tag: "v0.49.2"'
    assert_includes gemfile, '"~> 0.9", github: "bowerbird-app/RecordingStudio_logs", tag: "v0.9.0"'
    assert_includes gemfile, '"~> 0.12", github: "bowerbird-app/RecordingStudio_orderable", tag: "v0.12.4"'
    assert_includes gemfile, '"~> 1.33", github: "bowerbird-app/RecordingStudio_api", tag: "v1.33.0"'
    assert_includes gemfile, '"~> 6.1", github: "bowerbird-app/RecordingStudio_moveable", tag: "v6.1.1"'
    assert_includes gemfile, '"~> 0.5", github: "bowerbird-app/RecordingStudio_icons", tag: "v0.5.0"'
    assert_includes gemfile, 'gem "puma", ">= 8.0.3"'
    refute_match(/gem "puma", "8\./, gemfile)
    refute_includes gemfile, 'gem "view_component"'
    refute_includes gemfile, 'tag: "v7.7.1"'
    refute_includes gemfile, 'tag: "v0.54.0"'
    refute_includes gemfile, 'tag: "v1.2.0"'
    refute_includes gemfile, 'tag: "v0.16.0"'
    refute_includes gemfile, 'tag: "v0.9.1"'
    refute_includes gemfile, 'tag: "v0.7.0"'
    refute_includes gemfile, 'tag: "v0.1.378"'
    refute_includes gemfile, 'tag: "v0.36.0"'
    refute_includes gemfile, 'tag: "v2.19.0"'
    refute_includes gemfile, 'tag: "v0.32.1"'
    refute_includes gemfile, 'tag: "v0.8.1"'
    refute_includes gemfile, 'tag: "v1.15.0"'
    refute_includes gemfile, 'tag: "v6.0.1"'
    refute_includes gemfile, 'tag: "v0.4.1"'
    refute_includes gemfile, 'tag: "v4.7.0"'
    refute_includes gemfile, 'tag: "v0.1.196"'
    refute_includes gemfile, "recording_studio/v3.0.0"
    refute_includes gemfile, 'tag: "v4.6.0"'
    refute_includes gemfile, 'tag: "v4.5.0"'
    refute_includes gemfile, 'tag: "v4.2.2"'
    refute_includes gemfile, 'tag: "v4.2.1"'
    refute_includes gemfile, 'tag: "v4.2.0"'
    refute_includes gemfile, 'tag: "v0.17.0"'
    refute_includes gemfile, 'tag: "v0.15.0"'
    refute_includes gemfile, 'tag: "v0.8.0"'
    refute_includes gemfile, 'tag: "v0.5.1"'
    refute_includes gemfile, 'tag: "v0.1.177"'
    refute_includes gemfile, 'tag: "v0.1.133"'
    refute_includes gemfile, 'tag: "v0.10.1"'
    refute_includes gemfile, 'tag: "0.3.1"'
    refute_includes gemfile, 'tag: "0.4.0"'
  end

  def test_dummy_schema_includes_accessible_depends_on_recording_id
    schema = File.read(File.expand_path("dummy/db/schema.rb", __dir__))
    migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20260911024811_add_depends_on_recording_id_to_recording_studio_accesses.rb",
        __dir__
      )
    )

    assert_includes schema, 't.uuid "depends_on_recording_id"'
    assert_includes schema, "index_recording_studio_accesses_on_depends_on_recording_id"
    assert_includes migration, "add_column :recording_studio_accesses, :depends_on_recording_id, :uuid"
    assert_includes schema, 'create_table "recording_studio_access_invitations"'
    assert_includes schema, "idx_rs_access_invitations_token_digest"
    invitation_migration = File.read(
      File.expand_path(
        "dummy/db/migrate/20261001000011_create_recording_studio_access_invitations.rb",
        __dir__
      )
    )
    assert_includes invitation_migration, "create_table :recording_studio_access_invitations"

    assert_includes schema, 't.string "role", default: "view", null: false'
    role_migration = Dir[
      File.expand_path("dummy/db/migrate/*_change_recording_studio_accesses_role_to_string.rb", __dir__)
    ].sole
    assert_includes File.read(role_migration), "change_column :recording_studio_accesses, :role, :string"

    assert_includes schema, 'create_table "recording_studio_access_constraints"'
    assert_includes schema, "index_recording_studio_access_constraints_on_action"
    constraint_migration = Dir[
      File.expand_path("dummy/db/migrate/*_create_recording_studio_access_constraints.rb", __dir__)
    ].sole
    assert_includes File.read(constraint_migration), "create_table :recording_studio_access_constraints"

    assert_includes schema, 'create_table "recording_studio_access_rules"'
    assert_includes schema, "index_recording_studio_access_rules_on_action"
    rule_migration = Dir[
      File.expand_path("dummy/db/migrate/*_create_recording_studio_access_rules.rb", __dir__)
    ].sole
    assert_includes File.read(rule_migration), "create_table :recording_studio_access_rules"
  end

  def test_template_does_not_ship_copied_core_hooks_or_base_service
    lib = File.expand_path("../lib/recording_studio_internationalization", __dir__)

    refute File.exist?(File.join(lib, "hooks.rb"))
    refute File.exist?(File.join(lib, "services/base_service.rb"))
    refute File.exist?(File.join(lib, "services/example_service.rb"))
  end

  def test_template_example_capability_and_pages_migration_are_gone
    root = File.expand_path("..", __dir__)

    refute File.exist?(File.join(root, "lib/recording_studio_internationalization/capabilities/example.rb"))
    refute File.exist?(File.join(root, "lib/generators/recording_studio_internationalization/migrations"))
    assert_empty Dir[File.join(root, "db/migrate/*")]
    assert_empty RecordingStudio.configuration.enabled_recordable_types_for(:example)
  end

  def test_dummy_app_uses_recording_studio_default_layout
    application_controller_path = File.expand_path("dummy/app/controllers/application_controller.rb", __dir__)
    controller_source = File.read(application_controller_path)

    assert_includes controller_source, "recording_studio_layout"
    refute_includes controller_source, "UsesDefaultLayout"
    assert_includes controller_source, '"recording_studio/default_layout"'
    assert_includes controller_source, "devise_controller? ? \"application\""
    refute_includes controller_source, "flat_pack_sidebar"
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack_sidebar.html.erb", __dir__))
    refute File.exist?(File.expand_path("dummy/app/views/layouts/flat_pack/_sidebar.html.erb", __dir__))
  end

  def test_dummy_login_layout_keeps_flatpack_assets_without_tight_main_offset
    application_layout = File.read(File.expand_path("dummy/app/views/layouts/application.html.erb", __dir__))

    assert_includes application_layout, "recording_studio_locale_attributes"
    assert_includes application_layout, 'data-theme="rounded"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/variables"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/application"'
    assert_includes application_layout, 'stylesheet_link_tag "flat_pack/rich_text"'
    assert_includes application_layout, "javascript_importmap_tags"
    assert_includes application_layout, "min-h-screen"
    refute_includes application_layout, "mt-28"
    refute_includes application_layout, "flat_pack_sidebar"
  end

  def test_dummy_tailwind_keeps_flatpack_theme_selection_in_flatpack
    tailwind_source = File.read(File.expand_path("dummy/app/assets/tailwind/application.css", __dir__))

    assert_includes tailwind_source, "../../../vendor/engines/flat_pack/app/components"
    assert_includes tailwind_source, "../../../vendor/engines/recording_studio/app/views"
    refute_includes tailwind_source, "vendor/bundle/**/flatpack/app/components"
    refute_includes tailwind_source, "recordingstudio-*"
    refute_includes tailwind_source, "@theme"
    refute_includes tailwind_source, ":root {"
    refute_includes tailwind_source, "--color-fp-primary"

    head_partial = File.read(
      File.expand_path("dummy/app/views/recording_studio/_default_layout_head.html.erb", __dir__)
    )
    assert_includes head_partial, 'stylesheet_link_tag "flat_pack/application"'

    rake_task = File.read(File.expand_path("dummy/lib/tasks/tailwindcss.rake", __dir__))
    assert_includes rake_task, "FlatPack::Engine.root"
    assert_includes rake_task, "RecordingStudio::Engine.root"
    assert_includes rake_task, "tailwindcss:link_engine_sources"
  end

  def test_recording_studio_keeps_strict_recordable_declarations_enabled
    initializer_path = File.expand_path("dummy/config/initializers/recording_studio.rb", __dir__)
    initializer_source = File.read(initializer_path)

    assert_includes initializer_source, "config.require_recordable_declarations = true"
    assert_includes initializer_source, "config.authorize_write"
    assert_includes initializer_source, "next true if root_recording.nil?"
    refute_includes initializer_source, "allow_unauthorized_writes"
    assert_includes initializer_source, "config.recordable_types = [ \"Workspace\", \"Folder\", \"Page\" ]"
    refute_includes initializer_source, "config.include_children"
    refute_includes initializer_source, "config.features."
    refute_includes initializer_source, "v3"
  end

  def test_dummy_readme_explains_dummy_app_purpose
    readme_path = File.expand_path("dummy/README.md", __dir__)
    readme_source = File.read(readme_path)

    assert_includes readme_source, "This Rails app exists to validate the Recording Studio addon template"
    assert_includes readme_source, "/recording_studio"
    assert_includes readme_source, "redirects to `/`"
    refute_includes readme_source, "flat_pack_sidebar"
  end

  def test_product_readme_explains_host_and_gem_roles
    readme = File.read(File.expand_path("../README.md", __dir__))

    assert_includes readme, "Recording Studio gems define the vocabulary. Host applications define the languages."
    assert_includes readme, "recording_studio.presskits.actions.create"
    assert_includes readme, "recording_studio_language_selector"
    assert_includes readme, "recording_studio_internationalization:missing"
    assert_includes readme, "additional_profile_attributes"
    assert_includes readme, "does not add locale prefixes to URLs"
    refute_includes readme, "ExampleService"
    refute_includes readme, "GemTemplate"
  end

  def test_dummy_chrome_uses_the_dummy_translation_namespace
    helper = File.read(File.expand_path("dummy/app/helpers/application_helper.rb", __dir__))
    sign_in = File.read(File.expand_path("dummy/app/views/devise/sessions/new.html.erb", __dir__))
    locales = %w[en fr ja].map do |locale|
      YAML.safe_load_file(File.expand_path("dummy/config/locales/#{locale}.yml", __dir__))
    end

    assert_includes helper, 't("dummy.nav.sign_out")'
    refute_includes helper, 'text: "Sign out"'
    assert_includes helper, "href: main_app.destroy_user_session_path"
    refute_includes helper, "url: main_app.destroy_user_session_path"
    assert_includes sign_in, 't("dummy.sessions.title")'
    refute_includes sign_in, 'title: "Login"'
    locales.each do |data|
      locale = data.keys.first
      title = data.dig(locale, "dummy", "home", "title")

      assert_kind_of String, title
      refute_empty title
    end
    refute_equal locales[0].dig("en", "dummy", "home", "title"), locales[1].dig("fr", "dummy", "home", "title")
    refute_equal locales[0].dig("en", "dummy", "home", "title"), locales[2].dig("ja", "dummy", "home", "title")
  end

  def test_dummy_home_page_uses_demo_title_only
    view_path = File.expand_path("dummy/app/views/home/index.html.erb", __dir__)
    view_source = File.read(view_path)

    assert_includes view_source, 't("dummy.home.title")'
    assert_includes view_source, 't("dummy.home.subtitle")'
    assert_includes view_source, "FlatPack::Card::Component"
    assert_includes view_source, "dummy_page_nav"
    refute_includes view_source, 'title: "Template Demo"'
    refute_includes view_source, 'title: "Demo"'
    refute_includes view_source, "FlatPack::Breadcrumb::Component"
  end

  def test_dummy_docs_pages_use_minimal_flatpack_documentation_components
    docs_view_paths = Dir[File.expand_path("dummy/app/views/docs/*.html.erb", __dir__)].reject do |view_path|
      File.basename(view_path).start_with?("_")
    end
    refute_empty docs_view_paths

    docs_view_paths.each do |view_path|
      view_source = File.read(view_path)

      assert_includes view_source, "dummy_page_nav"
      assert_includes view_source, "FlatPack::PageTitle::Component"
      refute_includes view_source, "FlatPack::Card::Component"
      refute_includes view_source, "FlatPack::Breadcrumb::Component"
    end

    methods_view = File.read(File.expand_path("dummy/app/views/docs/methods.html.erb", __dir__))
    assert_includes methods_view, "FlatPack::SectionTitle::Component"
    assert_includes methods_view, "FlatPack::CodeBlock::Component"

    gem_views_view = File.read(File.expand_path("dummy/app/views/docs/gem_views.html.erb", __dir__))
    assert_includes gem_views_view, "FlatPack::Table::Component"
    refute_includes gem_views_view, "FlatPack::List::Component"

    recordable_types_view = File.read(File.expand_path("dummy/app/views/docs/recordable_types.html.erb", __dir__))
    assert_includes recordable_types_view, "FlatPack::List::Component"
    refute_includes recordable_types_view, "v3 parent/root"

    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_dummy_recordings_tree_view_omits_structure_section_copy
    recordings_tree_view = File.read(File.expand_path("dummy/app/views/docs/recordings_tree.html.erb", __dir__))

    assert_includes recordings_tree_view, 't("dummy.docs.recordings_tree.title")'
    assert_includes recordings_tree_view, "FlatPack::Tree::Component"
    recording_tree_partial = File.read(File.expand_path("dummy/app/views/docs/_recording_tree_node.html.erb", __dir__))
    assert_includes recording_tree_partial, "parent_builder.node"
    refute_includes recordings_tree_view, "Current structure"
    refute_includes recordings_tree_view, "This tree is generated from RecordingStudio::Recording records"
  end

  def test_engine_does_not_ship_a_home_view
    view_path = File.expand_path("../app/views/recording_studio_internationalization/home/index.html.erb", __dir__)

    refute File.exist?(view_path)
  end
end
