# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Lens < Data.define(:middle, :half)
      def self.between(first, last) = new(middle: (first + last) / 2, half: (last - first) / 2)

      def time(place) = middle + (half * place)

      def place(time) = (time - middle) / half

      def rate = 1 / half

      def blur
        # A time is rounded to the nearest Float too, which counts for more the
        # narrower the lens is.
        32 * Float::EPSILON * (1 + (size / half))
      end

      def narrow? = half < 256 * Float::EPSILON * size

      private def size = [1.0, middle.abs].max
    end
  end
end
