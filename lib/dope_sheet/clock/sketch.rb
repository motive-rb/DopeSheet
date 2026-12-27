# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Sketch < Data.define(:close, :rough)
      # A part that has more corners than this in one window is rough everywhere, as
      # noise is, and looking closer would never end.
      MANY = 500
      private_constant :MANY

      def self.of(part, window) = among([Look.at(part, window)]).finest

      def self.among(looks, others = []) = looks.partition(&:close?).then { |close, rough| new(close: others + close, rough:) }

      def finest = done? ? self : finer.finest

      def finer = Sketch.among(rough.flat_map { it.closer.looks }, close)

      def done? = !rough.size.between?(1, MANY)

      def looks = (close + rough).sort_by { it.window.from }
    end
  end
end
