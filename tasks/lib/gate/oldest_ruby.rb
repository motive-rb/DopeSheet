# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "bundler"

module Gate
  class OldestRuby
    def initialize(bin = ENV.fetch("OLDEST_RUBY_BIN")) = @bin = bin

    # The bundle that the caller runs in, if it runs in one, belongs to another
    # Ruby, so this Ruby starts outside it, with its folder first on PATH.
    def run(arguments) = Bundler.with_unbundled_env { system({ "PATH" => [@bin, ENV.fetch("PATH")].join(File::PATH_SEPARATOR) }, File.join(@bin, "ruby"), *arguments) } == true
  end
end
