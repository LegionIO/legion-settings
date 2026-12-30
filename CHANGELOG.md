# Legion::Settings Changelog

## [1.4.11] - 2026-12-30

### Fixed
- Use fully qualified Legion constant paths for overlay resolution, scoped entry and cleanup.
- Retain the existing private positional `deep_merge_for_overlay(base, overlay)` operation using the shared deep-merge implementation.

## [1.4.10] - 2026-12-30

### Fixed
- Preserve explicit false, zero and empty overlay values, selecting symbol keys by presence when both spellings exist.
- Apply nested overlays against loaded settings in order so nil reset boundaries discard old keys and arrays without changing the shared base or enclosing scope.

## [1.4.9] - 2026-12-21

### Fixed
- Run the Settings lease tests without installing `legion-crypt`. Pull request, push and scheduled checks now exercise the same standalone bundle.
- Test lease selection, rotation and reload publication through the resolver's provider contract without starting a Vault session.

## [1.4.8] - 2026-12-20

### Added
- `lex-` prefix-tolerant keying in the extensions catalog: `lex-github` and `github` address the same store entry and filter criterion, while entries preserve the exact registered name (#29).

### Fixed
- Derive `lex-llm-azure-foundry` as `llm/azure_foundry` (`Llm::AzureFoundry`), in sync with LegionIO's `Helpers::Segments` compound-suffix rule; the previous `llm/azure/foundry` derivation did not match the published gem's namespace (#29).
- `filter_tools(state: ...)` no longer drops tools whose extension entry is not registered; a tool is now excluded only when its extension exists in a different state (#29).
- Keep `lex-foo_bar` (flat) and `lex-foo-bar` (nested) distinct under catalog key normalization; no dash/underscore transliteration (#29).

## [1.4.7] - 2026-12-08

### Added
- Preserve extension, runner, function, and direct-declaration trigger provenance in normalized tool entries through `normalize_tool_trigger_metadata(metadata:, **)` (#26).
- Derive the existing `trigger_words` field as a stable, deduplicated projection while retaining legacy trigger-word input handling.

### Fixed
- Reject malformed or contradictory scoped trigger metadata before replacing a registered tool, without mutating producer-owned arrays or strings.

## [1.4.5] - 2026-11-01

### Fixed
- Preserve explicitly configured arrays, including empty allowlists, when registering module or library defaults; never restore disabled entries from defaults.
- Retain registered module defaults across `load(force: true)` while allowing freshly loaded user configuration to remain authoritative.

## [1.4.4] - 2026-10-31

### Fixed
- Lease rotation follows only the winning secret source, with typed paths through nested hashes and arrays.
- Preserve source declarations across repeated resolution and rotations; retire bindings when sources change or destinations disappear.
- Preserve lease declarations inside module-default arrays when normalizing the live settings tree, so reload can bind them again.
- Publish hot-reloaded settings and lease references together, including equal-value source changes. Invalid files or unresolved secrets leave the active loader and bindings intact.
- Keep Vault reads outside lease publication locks and scope read caches to each resolution.
- Remove ambiguous backtracking from Vault and lease URI parsing while preserving existing delimiter semantics.
- Accept extra keyword options in `Loader#load_file` while preserving the explicit `strict:` behavior.

### Documentation
- Clarify the process-local, shared in-memory settings model and its persistence, synchronization, and component-ownership boundaries.

### Compatibility
- Lease resolution requires `legion-crypt >= 1.5.38`; environment and literal-only settings remain usable without Crypt.

## [1.4.3] - 2026-10-30

### Fixed
- Library registration idempotency now checks the active loader, allowing defaults to be registered after loader replacement without discarding user overrides.

## [1.4.2] - 2026-08-14

### Fixed
- `Legion::Settings::Helper#settings` now resolves two-segment (nested) extensions to their nested settings path instead of a flat key. `lex-llm-vllm` (`Legion::Extensions::Llm::Vllm::Runners::DiscoveryRefresh`) resolves to `Legion::Settings[:extensions][:llm][:vllm]` — not the flat `:llm_vllm` key — and `lex-identity-entra` (`Legion::Extensions::Identity::Entra::Delegated::Runners::Login`) resolves to `[:extensions][:identity][:entra]`. All `lex-<a>-<b>` nested extensions (lex-llm-*, lex-identity-*, lex-agentic-*, etc.) were reading the wrong (empty) settings path in production; single-segment `lex-<name>` extensions were unaffected.
- Resolution is now segment-based: an explicit `segments` method (LegionIO's `Helpers::Base` mixin) is preferred; otherwise segments are derived from the class namespace, stopping at boundary words (Actor/Actors/Runners/Helpers/Transport/Data), with the gem boundary verified against the `Legion::Settings::Extensions` registry. Sub-module runners resolve to their parent gem's settings.

### Added
- Regression spec in `spec/legion/settings/helper_spec.rb` covering nested two-segment runner resolution (lex-llm-vllm, lex-identity-entra) that fails on the 1.4.0 flat-key helper.

### Changed
- `Settings#[]` and `Settings#dig` read the settings hash directly with string→symbol key fallback instead of rebuilding an indifferent-access hash tree on every read (`indifferent_access!` now only runs on explicit `to_hash` calls) — removes the boot-time O(n) rebuild per read.
- Overlay skips resolution when no overlay is active (fast path).
- Consolidated four duplicate deep-merge implementations into a shared `Legion::Settings::DeepMerge` module that preserves `Concurrent::Hash` type through merges.
- FQDN is lazy-resolved on first access instead of blocking at init; schema validation is deferred to `validate!` instead of running on every merge.

## [1.4.0] - 2026-04-29

### Added
- `Legion::Settings::Extensions` — thread-safe runtime registry for extensions, runners, and tools
- `register_extension`, `register_runner`, `register_tool` — registration methods called during LegionIO boot pipeline
- `transition(name, state)` — lifecycle state transitions (:discovered, :loaded, :running, :stopped)
- `extensions`, `runners`, `tools` — query methods returning frozen snapshots of all registered entries
- `find_extension`, `find_runner`, `find_tool` — lookup by name returning frozen copies
- `filter_tools(**criteria)` — filter by extension, deferred, sticky, mcp_tier, tags, category, state, source
- `filter_extensions(**criteria)` — filter by state, category, phase
- `unregister_extension(name)` — cascade-removes extension and its associated runners and tools
- `unregister_tool(name)` — remove a single tool
- `reset!` — clear all registries (for test cleanup)
- `extension_count`, `runner_count`, `tool_count` — convenience count methods
- All read operations return frozen duplicates to prevent mutation of registry internals
- Thread-safe reads and writes via `Concurrent::Map` without explicit locking

## [1.3.27] - 2026-04-27

### Added
- `Settings.reload!` — re-reads all previously loaded config files and re-resolves vault://, env://, and lease:// references; returns a hash of changed keys with old/new values; thread-safe via internal mutex
- `Settings.watch!` — registers a SIGHUP handler that triggers `reload!` in a background thread; optionally accepts a block for change notification
- `Settings.on_reload(&block)` — register callbacks invoked after `reload!` detects changes; multiple callbacks supported, called in order, rescue-safe
- Private `diff_settings` helper for deep comparison of old vs new config hashes
- Private `fire_reload_callbacks` for executing registered change callbacks

### Fixed
- `reload!` preserves programmatic module merges and reapplies `.legionio.env` overrides to the reloaded settings loader
- `watch!` no-ops when SIGHUP is unavailable and coalesces repeated SIGHUP events through a single reload worker
- Replaced deprecated helper logging method calls with direct `log.debug/info/warn/error` usage

## [1.3.26] - 2026-04-02

### Changed
- Added a runtime dependency on `legion-logging >= 1.4.0` and moved `Settings`, `Loader`, `Resolver`, `ProjectEnv`, and `AgentLoader` onto component-aware logging helpers
- Added `Legion::Logging::Helper` integration to top-level `Settings` access and DNS bootstrap logging so component tags and per-component levels apply consistently
- `extensions.default_extension_settings` now defaults to `{}` instead of injecting a synthetic logger config
- `Legion::Settings::Helper#settings` now returns `{}` when an extension has no explicit settings
- `region.default_affinity` now defaults to `any`
- `[]`, `dig`, and no-arg `load` now share the same project-env-aware load path, and the README now documents the actual `load`/`Loader.default_directories` split

### Fixed
- `validate!` now clears stale validation errors before rebuilding state, and nested schema branches now fail when a hash-shaped setting is replaced with a scalar
- Loader mutation paths now invalidate indifferent-access and digest caches consistently, `load_module_default` no longer overwrites existing scalar settings, and resolver traversal now handles arrays of hashes
- `Resolver` now treats clustered Vault connectivity from `Legion::Crypt` as available for `vault://` resolution instead of relying only on the top-level `crypt.vault.connected` flag
- Logger-backed settings code paths now use consistent `log.debug/info/warn/error` behavior instead of mixed direct `Legion::Logging.*` calls

## [1.3.25] - 2026-03-31

### Added
- `Settings.with_overlay(overrides) { }` — thread-local request-scoped settings overlay for per-tenant LLM routing without node restarts; nestable, cleans up via ensure block (closes #9)
- `Settings.load_project_env(start_dir:)` — discovers and loads `.legionio.env` from Dir.pwd upward; dot-notation keys (`llm.default_model=haiku`) map to nested settings paths; auto-called during `Settings.load` (closes #10)
- `Legion::Settings::Overlay` module — thread-local overlay storage with `with_overlay`, `current_overlay`, `overlay_for`, `clear_overlay!`
- `Legion::Settings::ProjectEnv` module — env file discovery, parsing, and merging
- Resolution order: request overlay > project `.legionio.env` > global settings
- 44 new specs covering overlay scoping/nesting/cleanup, thread isolation, `.legionio.env` parsing, discovery, key mapping, and resolution order

## [1.3.24] - 2026-03-30

### Added
- `absorbers_defaults` method providing default settings for absorber sources (enabled, max_depth, sources: meetings/email_inbox/github/files)
- `absorbers` key in `default_settings` wired to `absorbers_defaults`
- Spec coverage for `absorbers_defaults` and presence of `absorbers` key in defaults
- Spec asserting `lex-cortex` is not included in `extensions.gaia` defaults

### Changed
- `absorbers_defaults`: `sources.github.enabled` now defaults to `true`
- `absorbers_defaults`: `sources.files.enabled` now defaults to `true`
- `absorbers_defaults`: `sources.files.extensions` expanded to include `pptx` and `rtf`
- `logging_defaults`: `log_file` now defaults to `./legionio/logs/legion.log` instead of `nil`
- `logging_defaults`: `transport.enabled` now defaults to `true` instead of `false`
- Removed `lex-cortex` from `extensions.gaia` default list

### Fixed
- Updated specs to match revised `log_file`, `transport.enabled`, and absorbers defaults (closes #7)

## [1.3.23] - 2026-03-30

### Changed
- Internal refactor: version bump placeholder (superseded by 1.3.24)

## [1.3.22] - 2026-03-27

### Added
- Specs for `logging_defaults` covering all structured fields including `trace` and `transport.*` sub-keys

### Changed
- README updated with version badge (1.3.22) and Logging Defaults section documenting `transport` sub-key

## [1.3.21] - 2026-03-27

### Changed
- Replace `logging` defaults (`location`, `backtrace_logging`) with structured fields: `format`, `log_file`, `log_stdout`, `async`, `include_pid`, and `transport` sub-key for forwarding flags
- Extract `logging_defaults` helper method to keep `default_settings` within method length limit

### Fixed
- Prefer RFC-1918 private addresses over CGNAT (100.64.0.0/10) in client IP detection

## [1.3.20] - 2026-03-27

### Fixed
- Add 1-second timeout to FQDN detection to prevent boot hang on slow DNS
- Downgrade FQDN detection failure log from warn to debug

### Added
- `Resolver#resolve_vault`: debug logging for vault path, key, cache hits, returned data structure, and extracted values

## [1.3.18] - 2026-03-24

### Added
- `Legion::Settings::Validators::Tls` — validates TLS settings blocks (transport, data, api, security) with warnings for weak verify modes, errors for insecure sslmode in production, and missing cert paths

## [1.3.17] - 2026-03-24

### Changed
- `load` is now idempotent: reuses existing Loader, only sets `@loaded` when config files are provided, skips on subsequent calls unless `force: true`
- `[]`, `dig`, `merge_settings`, `set_prop`, `validate!`, `resolve_secrets!`, `errors` now use lightweight `ensure_loader` (env vars only, no DNS bootstrap) instead of triggering full `load`
- Module merges via `merge_settings` at require-time no longer trigger DNS bootstrap or create a new Loader

### Added
- `loaded?` class method to check if settings have been fully loaded with config files
- `reset!` class method to clear all state (loader, schema, cross-validations) for testing
- `ensure_loader` private method: creates minimal Loader with env vars only, no DNS bootstrap

## [1.3.16] - 2026-03-24

### Fixed
- `Loader#load_module_settings` and `#load_module_default` now reset `@indifferent_access = false` after replacing `@settings` with a new plain Hash from `deep_merge`, preventing stale state where string key access silently returned nil on subsequent `to_hash` calls (fixes #4)

## [1.3.15] - 2026-03-23

### Added
- `Loader.default_directories` class method: canonical settings directory discovery with `LEGION_SETTINGS_DIRS` env var override
- Returns `~/.legionio/settings` + `/etc/legionio/settings` (unix) or `~/.legionio/settings` + optional `%APPDATA%\legionio\settings` (windows, when APPDATA is set)
- `log_info` private helper for info-level logging in Loader

### Changed
- `load_directory` logging upgraded from debug to info level

## [1.3.14] - 2026-03-22

### Added
- `Legion::Settings::Helper` module: injectable `settings` mixin for LEX extensions
- Derives extension key from `lex_filename` or class name (in priority order)
- Returns default logger config when no extension settings are configured

## [1.3.13] - 2026-03-22

### Changed
- Updated `legion-json` dependency version constraint from `>= 1.2` to `>= 1.2.0` (explicit 3-part version)

## [1.3.12] - 2026-03-22

### Changed
- Added logging to all silent rescue blocks in settings.rb, loader.rb, resolver.rb, and dns_bootstrap.rb

## [1.3.11] - 2026-03-22

### Added
- `loader.rb`: debug logging on `load_directory` (file count), `load_module_settings`, and `load_module_default` (module name)
- `loader.rb`: warn logging in `start_dns_background_refresh`, `read_resolv_config`, and `detect_fqdn` rescue blocks
- `settings.rb`: info logging on successful load (file count), validate! success, and debug on resolve_secrets! completion
- `settings.rb`: warn logging before raising `ValidationError` in production mode
- `dns_bootstrap.rb`: warn on HTTP fetch failure, debug on cache hit, warn when corrupt cache is deleted
- `agent_loader.rb`: warn on file parse failure, debug on agent loaded

## [1.3.10] - 2026-03-22

### Added
- `extensions.parallel_pool_size` setting (default: 24) to control thread pool size for parallel extension loading

## [1.3.9] - 2026-03-21

### Added
- `region` settings block: `current`, `primary`, `failover`, `peers`, `default_affinity` (prefer_local), `data_residency`
- `process` settings block: `role` (default: 'full') for process role configuration
- `:region` and `:process` added to `CORE_MODULES` for schema validation coverage
- 16 new specs (262 total, 0 failures)

## [1.3.8] - 2026-03-20

### Added
- `AgentLoader` module for loading YAML/JSON agent definitions from a directory
- `AgentLoader.load_agents(directory)` — returns validated agent definitions as symbol-keyed hashes
- `AgentLoader.load_file(path)` — parses `.yaml`, `.yml`, and `.json` agent definition files
- `AgentLoader.valid?(definition)` — validates required `name` and `runner.functions` keys

## [1.3.7] - 2026-03-20

### Added
- `enterprise_privacy?` class method: returns true when `LEGION_ENTERPRISE_PRIVACY=true` env var or `enterprise_data_privacy` setting is set
- `LEGION_ENTERPRISE_PRIVACY` env var loaded into settings via `Loader#load_privacy_env`

## [1.3.6] - 2026-03-20

### Fixed
- Guard all `Legion::Logging` calls in loader with `defined?` check to prevent `NameError` when legion-logging is not loaded (fixes CI for downstream gems like legion-transport)

## [1.3.5] - 2026-03-19

### Added
- DNS-based bootstrap discovery: auto-detect corporate config from `legion-bootstrap.<search-domain>`
- `Settings[:dns]` populated with FQDN, default domain, search domains, and nameservers
- `DnsBootstrap` class with DNS resolution, HTTPS fetch, local caching, and background refresh
- First boot blocks on fetch; subsequent boots use cache with async refresh
- Opt-out via `LEGION_DNS_BOOTSTRAP=false` environment variable

## [1.3.4] - 2026-03-18

### Fixed
- Added `logger` gem to test dependencies for Ruby 4.0 compatibility

## [1.3.3] - 2026-03-17

### Fixed
- Config JSON parse error now includes the filename at ERROR level instead of burying it in DEBUG

## [1.3.2] - 2026-03-17

### Added
- `dig(*keys)` method on `Legion::Settings` and `Legion::Settings::Loader` for nested key access

## [1.3.1] - 2026-03-16

### Added
- `lease://name#key` URI scheme in secret resolver for dynamic Vault leases
- Delegates to `Legion::Crypt::LeaseManager` for lease data lookup
- Registers reverse references for push-back on credential rotation

## [1.3.0] - 2026-03-16

### Added
- Universal secret resolver: `vault://` and `env://` URI references in any settings value
- Fallback chain support via arrays (first non-nil wins)
- `Legion::Settings.resolve_secrets!` method for explicit resolution phase
- Vault read caching within a single resolution pass

## [1.2.2] - 2026-03-16

### Added
- `role` key in default settings with `profile` and `extensions` fields for extension profile filtering

## v1.2.1

### Added
- `dev_mode?` method — returns true when `LEGION_DEV=true` env var or `Settings[:dev]` is set
- Dev mode soft validation: `validate!` warns instead of raising when dev mode is active
- Warning output via `Legion::Logging.warn` (falls back to `$stderr` if logging unavailable)

## v1.2.0
Moving from BitBucket to GitHub. All git history is reset from this point on
