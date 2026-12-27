# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "bundler"

module Gate
  class OldestRuby
    def initialize(bin = ENV.fetch("OLDEST_RUBY_BIN")) = @bin = bin

    def run(arguments) = Bundler.with_unbundled_env { system(environment, File.join(@bin, "ruby"), *arguments) } == true

    # Bundler leaves out the gems of the checks that this Ruby doesn't run,
    # several of which compile.
    private def environment = { "BUNDLE_WITHOUT" => "check", "PATH" => [@bin, ENV.fetch("PATH")].join(File::PATH_SEPARATOR) }
  end
end
