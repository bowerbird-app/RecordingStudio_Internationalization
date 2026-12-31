# Migration Notes

## Current Requirements

- Ruby 3.3 or newer
- Rails 8.1 or newer
- Recording Studio 7.0 or newer, below 8 (`>= 7.0, < 8` in the gemspec; root and dummy GitHub tag `v7.17.0`)
- Accessible dummy tag `v0.70.0`, Trashable dummy tag `v1.3.4` (`require: false`; required by Accessible), Root Switchable dummy tag `v0.22.1`, Metrics dummy tag `v0.11.1`, and Cache dummy tag `v0.10.0`
- FlatPack dummy tag `v0.5.42` and `view_component` (resolved from FlatPack, not a Gemfile pin). FlatPack requires `tailwind_merge` `>= 1.5.2`. The API gem adds `redis`.
- Users dummy tag `v0.59.0` (`require: false`), Admin dummy tag `v2.34.1` (`require: false`), Attachable dummy tag `v0.49.2` (`require: false`)
- Logs `v0.9.0`, Orderable `v0.12.4`, API `v1.33.0`, Moveable `v6.1.1`, and Icons `v0.5.0` (`require: false`). Admin, Users, and Attachable need them, and they are not on RubyGems. The dummy keeps `config/recording_studio_api.yml` because the API gem is in the bundle.
- Public RubyGems and GitHub access for dependency installation

## Verification

Install both bundles and run the complete gem and dummy app test path:

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

Run the dummy app from its directory for browser verification:

```bash
cd test/dummy
bin/dev
```

Use the [FlatPack repository](https://github.com/bowerbird-app/flatpack) and the live FlatPack demo linked from the top-level README for current component documentation.
