# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.4.0] - 2026-12-31

Development and dummy pins move to the current Recording Studio, sibling, and FlatPack tags. The published gemspec range is unchanged, so this is a development and dummy dependency bump. Runtime dependencies stay `rails` `>= 8.1.0` and `recording_studio` `>= 7.0, < 8.0`.

### Changed

- Root Gemfile pins Recording Studio `~> 7.17` at `v7.17.0` and FlatPack `~> 0.5` at `v0.5.42`.
- Dummy Gemfile pins: Recording Studio `v7.17.0`, Accessible `v0.70.0`, Trashable `v1.3.4`, Root Switchable `v0.22.1`, Metrics `v0.11.1`, Cache `v0.10.0`, FlatPack `v0.5.42`, Users `v0.59.0`, Admin `v2.34.1`, Attachable `v0.49.2`, Logs `v0.9.0`, API `v1.33.0`, Moveable `v6.1.1`, and Icons `v0.5.0`.
- Dummy Gemfile adds Orderable `~> 0.12` at `v0.12.4` with `require: false`. Admin `v2.34.1` requires Orderable, and it is not on RubyGems.
- Git pins use `~> major.minor` plus the tag. `view_component` stays unpinned in the Gemfiles.
- Security: lockfile-only dependency updates (action_text-trix 2.1.20, bootsnap 1.27.1, brakeman 8.1.1, crass 1.0.10, jwt 3.3.1, kamal 2.13.0, net-ssh 7.3.10, nokogiri 1.20.0, omniauth 2.4.3, puma 8.2.1, rack 3.2.9, rack-protection 4.2.2, rdoc 8.2.0, simplecov 1.3.3, websocket-driver 0.9.2, websocket-extensions 0.2.0).
- Ruby 3.3.14 (.ruby-version) for CVE-2026-132825.

### Upgrade notes

- The gemspec still requires `recording_studio` `>= 7.0, < 8.0` and `rails` `>= 8.1.0`. Hosts already on Recording Studio 7 can bundle this release without a gemspec change.
- This gem ships no migration. Copying the dummy Gemfile means adding the Orderable git pin beside Logs, API, Moveable, and Icons.
- Hosts moving FlatPack from 0.1 to 0.5 should rebuild Tailwind. Recording Studio 7.8 notes that FlatPack 0.2 drops the manual `flat_pack/heroicons` importmap pin.

## [0.3.1] - 2026-11-18

Development and dummy pins move to the current Recording Studio and FlatPack tags. The published gemspec range is unchanged.

### Changed

- Root Gemfile pins Recording Studio `v7.7.1` and FlatPack `v0.1.378`.
- Dummy Gemfile pins: Recording Studio `v7.7.1`, Accessible `v0.54.0`, Trashable `v1.2.0`, Root Switchable `v0.16.0`, Metrics `v0.9.1`, Cache `v0.7.0`, FlatPack `v0.1.378`, Users `v0.36.0`, Admin `v2.19.0`, Attachable `v0.32.1`.
- Dummy Gemfile also pins Logs `v0.8.1`, API `v1.15.0`, Moveable `v6.0.1`, and Icons `v0.4.1`. Admin, Users, and Attachable require those gems, and they are not on RubyGems. Each is `require: false`.
- The dummy has `config/recording_studio_api.yml` because the API gem is now in the bundle.
- Lockfiles resolve `tailwind_merge` 1.5.6. FlatPack `v0.1.378` requires `tailwind_merge` `>= 1.5.2, < 2`. The dummy lock also adds `redis` 5.4.1 and `redis-client` 0.31.0 because the API gem requires `redis` `~> 5.3`. `view_component` stays 4.24.0.
- Root and dummy Gemfiles require `puma` `>= 8.0.3`. Lockfiles resolve `puma` 8.1.2. The constraint is a floor, not an exact pin.

### Upgrade notes

- The gemspec still requires `recording_studio` `>= 7.0, < 8.0` and `rails` `>= 8.1.0`. Hosts already on Recording Studio 7 can bundle this release without a gemspec change.
- This gem ships no migration. Copying the dummy Gemfile means adding the Logs, API, Moveable, and Icons git pins, and a `config/recording_studio_api.yml` with `shared: {}` when the API gem is installed.
- Hosts moving to Recording Studio 7.7 must run the Recording Studio 7.4, 7.5, and 7.7 root-index migrations. Recording Studio 7.5 and 7.7, and API 1.4 and 1.7, require hosts to run them. Only this repo's dummy app leaves them out.

## [0.3.0] - 2026-11-15

Requires Recording Studio 7. Roots are created with `create_root_recording!`. `root_recording_for` only finds an existing root.

### Breaking

- Requires `recording_studio` `>= 7.0, < 8.0`. Recording Studio 6 no longer resolves.
- `rails` is now `>= 8.1.0`.

### Changed

- Root and dummy Gemfiles pin Recording Studio `v7.0.0`. Lockfiles resolve `view_component` 4.24.0. Dummy `msgpack` is 1.8.7.
- Dummy Accessible pin is `v0.43.1` and Trashable is `v0.16.1`, the tags that resolve with core 7. Root Switchable, Metrics, Cache, FlatPack, Users, Admin, and Attachable pins are unchanged.
- Dummy seeds create workspace roots with `create_root_recording!`. The root switcher still looks roots up with `root_recording_for`.
- The dummy host sets `config.authorize_write`. A persisted user may create a root (`root_recording` is nil). Later writes need an Accessible role on that root.

### Upgrade notes

- Move the host to Recording Studio 7.0 before bundling this release.
- Replace `root_recording_for` calls that created a root with `create_root_recording!`. Leave real lookups on `root_recording_for` and handle `nil`.
- Set `config.authorize_write`. A persisted user may create a root when `root_recording` is nil. Pass an actor on writes.
- No migration in this gem. Apply Recording Studio's `recording_studio_events.root_recording_id` migration if the host schema does not have that column yet.

## [0.2.3] - 2026-11-15

### Changed

- Allow recording_studio < 8.0 (core 7 phase 1)

## [0.2.2] - 2026-11-05

### Changed

- Lockfiles resolve Rails 8.1.4.1. rack, nokogiri, loofah, and rails-html-sanitizer stay at their current patched versions. Dummy net-ssh is 7.3.8.

## [0.2.1] - 2026-11-04

The language selector submits when the select changes, so the Change language button no longer sits beside it on a phone. Dummy Sign out uses a real link.

### Changed

- The language selector uses FlatPack's `flat-pack--auto-submit` controller. Changing the select submits the form. The Change language button renders only inside `<noscript>`.
- Dummy Sign out uses FlatPack Button `href:` instead of `url:`, so the control is a real link with Turbo DELETE.

### Upgrade notes

- No migration and no configuration change.
- The helper API is unchanged. Hosts that overrode `locales/_selector.html.erb` should copy the auto-submit controller onto the form, the `change` action onto the select, and keep the submit button inside `<noscript>`.

## [0.2.0] - 2026-10-29

Removed the unused `config.hooks.extend_model` / `extend_controller` API. The install generator no longer writes FlatPack Tailwind sources. This release requires Recording Studio 6.1 or newer. Dummy docs label recordings with Recording Studio's helpers, and the dummy pins move to current sibling tags.

### Breaking

- Requires `recording_studio` `>= 6.1, < 7`. Recording Studio below 6.1 no longer resolves.

### Removed

- `config.hooks.extend_model` and `config.hooks.extend_controller` are no longer applied. `before_initialize`, `on_configuration`, and `after_initialize` are unchanged.

### Changed

- The install generator adds only this gem's Tailwind `@source` lines. For FlatPack's sources, run `bin/rails generate flat_pack:install`.
- Dummy docs `/docs/methods` shows `RecordingStudio.recordable_name` and `RecordingStudio.recordable_type_label`. `/docs/recordings_tree` uses those helpers and lists only the current root.
- Dummy Gemfile pins: Recording Studio `v6.3.0`, Accessible `v0.23.1`, Trashable `v0.12.0`, Root Switchable `v0.11.2`, Metrics `v0.7.0`, Cache `v0.6.0`, FlatPack `v0.1.329`, view_component `4.20.0` (resolved, not a Gemfile pin), Users `v0.26.5` (`require: false`), Admin `v2.5.1` (`require: false`), Attachable `v0.22.0` (`require: false`).
- The dummy shell uses `recording_studio_layout` and FlatPack cards use `background`, `border`, and `shadow`. Recording Studio 6 dropped `UsesDefaultLayout`, and FlatPack 0.1.329 rejects `Card` `style:`.
- Coverage reports are no longer tracked.
- Lockfiles take the lowest patched `crass` (`1.0.7` → `1.0.8`) and, in the dummy lock, `net-ssh` (`7.3.3` → `7.3.5`). The security workflow audits this branch's dummy lock, so those two gems cannot stay on the vulnerable releases.

### Upgrade notes

- No migration.
- Delete any `config.hooks.extend_model` or `config.hooks.extend_controller` blocks registered on this gem. They no longer run. Use Recording Studio for model and controller extension.
- Requires `recording_studio` `>= 6.1, < 7`.
- Before you run `bin/rails generate flat_pack:install`, remove the old FlatPack `@source` lines from the host's Tailwind file. This generator used to write those lines. FlatPack's installer writes its own sources, and leftover lines should not stay beside them.
- The pin list above is the dummy app and its lockfile. The root Gemfile pins Recording Studio `v6.3.0` for the gem suite.

## [0.1.8] - 2026-10-27

Widened the `recording_studio` runtime constraint so hosts and sibling gems on 6.x, including 6.1.0, can resolve this gem.

### Changed

- `recording_studio` dependency is now `>= 4.2, < 7` (was `~> 4.2`). 4.x and 5.x still resolve; 6.x is allowed.

### Upgrade notes

- No migration and no configuration change. Hosts already on Recording Studio 4.x or 5.x are unchanged. Hosts on 6.x can now bundle this gem.

## [0.1.2] - 2026-10-07

The dummy app now translates its own chrome. Switching English, French, or Japanese updates titles, card headings, Sign out, and the sign-in form, not only the sample gem strings.

### Changed

- Dummy views wrap host copy in `dummy.*` keys for `en`, `fr`, and `ja`.

### Upgrade notes

- No migration and no configuration change. Host apps are unchanged.

## [0.1.1] - 2026-10-06

The gem's English file now contains only the language selector. Sample inbox and press kit strings were fixtures for the dummy app, and they belong with the gems that own those screens.

### Changed

- Removed `recording_studio.messages` and `recording_studio.presskits` from the packaged English locale.

### Upgrade notes

- No migration and no configuration change.
- If a host was showing "Inbox", "No messages yet", or "Press kits" from this gem, move those strings into the gem that owns the screen, or into the host's locale file.

## [0.1.0] - 2026-10-06

First release of the Recording Studio internationalization gem. The repository started from the Recording Studio gem template and is now this engine.

### Added

- Host configuration for available locales, the default locale, an optional country header, and the method that returns the signed-in user.
- Per-request locale resolution. An explicit choice beats a saved user preference, a cookie, `Accept-Language`, an optional country guess, the host default, and English.
- English fallback through Rails I18n when the host has not configured fallbacks itself.
- A language selector helper and `lang` / `dir` attributes. The host decides where they appear.
- Optional profile persistence when `recording_studio_user` is installed and `:locale` is allowlisted. The gem does not depend on that gem.
- `recording_studio_internationalization:missing` and `recording_studio_internationalization:export` for the `recording_studio` translation namespace.

### Upgrade notes

- Add `gem "recording_studio_internationalization"` and run `bin/rails generate recording_studio_internationalization:install`.
- No migration. An application that adds nothing else runs in English.
- To offer another language, list it in `available_locales` and add a host locale file. Recording Studio gems keep shipping English only.
- To remember a signed-in user's language, install Recording Studio Users and add `:locale` to `additional_profile_attributes`.
