# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Look < Data.define(:part, :window, :points, :series)
      # Where Chebyshev's polynomial of degree 16 peaks, both ends included, found from
      # where that of degree 1 does by halving angles. Math.cos would give them too,
      # but not to the last bit alike on every system, as Math.sqrt does.
      PLACES = (1..4).reduce([-1.0, 1.0]) { |places, _| places.flat_map { |place| Math.sqrt((1 + place) / 2).then { [it, -it] } } }.uniq.sort.freeze

      # How much each number counts in each term: those at the ends, half as much.
      WEIGHTS = PLACES.map { |place| Waves.new(place:).first(16).map { it / ((place.abs < 1) ? 8 : 16) } }.transpose.freeze

      # A curve that follows the part has no more terms than this of the 16 that it
      # could have. The others are faint.
      FEW = 13
      private_constant :PLACES, :WEIGHTS, :FEW

      def self.at(part, window) = window.lens.then { |lens| through(PLACES.map { Point.of(part, lens.time(it)) }, part:, window:) }

      def self.through(points, **) = new(points:, series: Series.new(terms: terms(points.map(&:number))), **)

      private_class_method def self.terms(numbers) = WEIGHTS.map { Waves.sum(it, numbers) }

      def curve = Curve.new(lens:, series: clear)

      def close? = window.narrow? || clear.terms.size <= FEW

      def closer = Closer.new(part:, window:, points:)

      private def lens = window.lens

      private def clear = series.clear(lens.blur * height)

      private def height = points.map { it.number.abs }.max
    end
  end
end
