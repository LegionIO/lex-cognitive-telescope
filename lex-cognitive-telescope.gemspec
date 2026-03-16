# frozen_string_literal: true

require_relative 'lib/legion/extensions/cognitive_telescope/version'

Gem::Specification.new do |spec|
  spec.name          = 'lex-cognitive-telescope'
  spec.version       = Legion::Extensions::CognitiveTelescope::VERSION
  spec.authors       = ['Esity']
  spec.email         = ['matthewdiverson@gmail.com']
  spec.license       = 'MIT'

  spec.summary       = 'Cognitive telescope LEX — long-range foresight through focus vs breadth trade-offs'
  spec.description   = 'Models the focus-depth vs breadth trade-off in agentic reasoning. ' \
                       'Telescopes zoom into distant possibilities (deep-field) or survey the ' \
                       'wide landscape (wide-field). Observations record detail levels based on ' \
                       'magnification and distance, enabling the agent to balance exploration breadth ' \
                       'with analytical depth.'
  spec.homepage      = 'https://github.com/LegionIO/lex-cognitive-telescope'

  spec.required_ruby_version = '>= 3.4'

  spec.metadata['homepage_uri']          = spec.homepage
  spec.metadata['source_code_uri']       = spec.homepage
  spec.metadata['documentation_uri']     = "#{spec.homepage}#readme"
  spec.metadata['changelog_uri']         = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata['bug_tracker_uri']       = "#{spec.homepage}/issues"
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir.chdir(__dir__) { `git ls-files -z`.split("\x0") }

  spec.require_paths = ['lib']
  spec.add_development_dependency 'legion-gaia'
end
