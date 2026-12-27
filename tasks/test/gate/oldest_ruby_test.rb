# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "rbconfig"
require "yaml"
require "gate/oldest_ruby"

class OldestRubyTest < Minitest::Test
  ROOT = File.expand_path("../../..", __dir__)

  def test_runs_the_command_with_its_ruby_first_on_the_path
    script = "exit ENV.fetch('PATH').start_with?(#{RbConfig::CONFIG['bindir'].dump}) && !ENV.key?('BUNDLE_GEMFILE')"

    assert Gate::OldestRuby.new(RbConfig::CONFIG["bindir"]).run(["-e", script])
  end

  def test_says_that_a_command_failed = refute Gate::OldestRuby.new(RbConfig::CONFIG["bindir"]).run(["-e", "exit 1"])

  def test_the_oldest_ruby_is_the_oldest_that_the_gemspec_allows
    # Outside the bundle of these tests, whose gems that Ruby doesn't have.
    version = Bundler.with_unbundled_env { IO.popen([File.join(ENV.fetch("OLDEST_RUBY_BIN"), "ruby"), "-e", "print RUBY_VERSION"], &:read) }

    assert_equal oldest_allowed, Gem::Version.new(version).segments.first(2).join(".")
  end

  def test_rubocop_reads_the_code_as_the_oldest_ruby_does = assert_equal oldest_allowed, YAML.safe_load_file(File.join(ROOT, ".rubocop.yml")).dig("AllCops", "TargetRubyVersion")

  private def oldest_allowed
    gemspec = Dir.glob(File.join(ROOT, "*.gemspec")).first
    Gem::Specification.load(gemspec).required_ruby_version.requirements.first.last.segments.first(2).join(".")
  end
end
