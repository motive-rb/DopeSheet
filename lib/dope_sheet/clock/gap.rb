# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Gap < Data.define(:before, :after)
      def self.across(points) = new(before: points.fetch(0), after: points.fetch(-1))

      def self.widest(gaps) = gaps.sort_by(&:rise).fetch(-1)

      def rise = before.rise(after)

      def jump(part) = closed? ? nil : sheer(closest(part))

      def split(window) = window.outside(before.time, after.time)

      def closest(part) = closed? ? self : steeper(part).closest(part)

      def steeper(part) = Gap.widest(halves(Point.of(part, lens.middle)))

      def closed? = lens.narrow?

      # However steep a curve is, less of its rise is left the narrower the gap gets.
      # All of a jump's is.
      private def sheer(gap) = (gap.rise > 0.9 * rise) ? gap : nil

      private def halves(point) = [with(after: point), with(before: point)]

      private def lens = Lens.new(first: before.time, last: after.time)
    end
  end
end
