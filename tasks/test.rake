# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "lib/gate/oldest_ruby"

namespace :test do
  PACKAGES.each do |package|
    desc "Run the tests of #{package.name}, which fail below 100% coverage of a file of its lib/"
    task(package.name) { sh(*package.test_command("tasks/run_tests.rb")) }
  end
end

desc "Run the tests of every package, one after another"
task test: PACKAGES.map { "test:#{it.name}" }

namespace :oldest_ruby do
  desc "Install the gems for the oldest Ruby that the gemspec allows"
  task(:setup) { Gate::OldestRuby.new.run(%w[-S bundle install]) or abort }

  # The tests run without Rake there, whose tasks load the gems of the checks.
  desc "Run the gem's tests on the oldest Ruby that the gemspec allows"
  task(:test) { Gate::OldestRuby.new.run(["-S", "bundle", "exec", "ruby", *PACKAGES.find(&:gem?).test_arguments("tasks/run_tests.rb")]) or abort }
end
