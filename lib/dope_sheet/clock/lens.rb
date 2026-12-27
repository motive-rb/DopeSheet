# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Lens < Data.define(:first, :last)
      def middle = (first + last) / 2

      def half = (last - first) / 2

      def time(place)
        # Rounding can put an end of the lens a hair outside it, and an end of an
        # endless lens far outside it.
        (middle + (half * place)).clamp(first, last)
      end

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
