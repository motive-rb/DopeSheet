# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat
    class Position < Data.define(:bar, :beat)
      # Shares of a beat finer than this come from rounding, and nobody could notice them.
      DIGITS = 9
      private_constant :DIGITS

      def initialize(bar:, beat:)
        beat = Floating.of(beat)
        super
      end

      def self.rounded(count) = count.round(DIGITS) #: Float

      def self.after(bars, beats) = new(bar: bars + 1, beat: rounded(beats + 1))

      def to_s = "bar #{bar}, beat #{(beat % 1).zero? ? beat.to_i : beat}"
    end
  end
end
