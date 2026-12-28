# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Look < Data.define(:time, :number, :still)
      # However a Float rounds a number, it's within this share of it.
      ROUNDING = 1e-15
      private_constant :ROUNDING

      def self.at(part, time) = new(time:, number: Clock::Point.of(part, time).number, still: false)

      def resting = with(still: true)

      def way_to(mark) = (mark == number) ? 0 : side(mark)

      def there?(mark, way) = way * (mark - number) <= leeway(mark)

      def past?(mark, way) = way * (mark - number) <= 0

      def at?(mark) = (mark - number).abs <= leeway(mark)

      private def side(mark) = (mark > number) ? 1 : -1

      def stops_at?(mark) = still && at?(mark)

      # A number can come as near a mark as rounding long before it arrives, so it only
      # counts as there where it stops or turns.
      private def leeway(mark) = still ? Crossing.leeway(mark) : mark.abs * ROUNDING
    end
    private_constant :Look
  end
end
