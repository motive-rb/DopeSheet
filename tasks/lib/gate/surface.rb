# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "declaration"
require_relative "signatures"

module Gate
  class Surface < Data.define(:root, :names)
    def self.signatures(root) = Signatures.new(root:, folder: "sig").public_files

    def faults = declared.then { [*misplaced(it), *missing(it)] }

    private def misplaced(declared) = declared.reject { |_, name| names.include?(name) }.map { |path, name| "#{path}: #{name} is private, so its signature belongs under sig/_internal/" }

    private def missing(declared) = (names - declared.map(&:last)).map { "#{it} is public, so its signature belongs in sig/, outside sig/_internal/" }

    private def declared = Surface.signatures(root).flat_map { |path| declarations(path).map { [path, it] } }

    private def declarations(path) = members(path).flat_map { Declaration.new(member: it, outer: nil).names }

    private def members(path) = RBS::Parser.parse_signature(File.read(File.join(root, path))).fetch(2)
  end
end
