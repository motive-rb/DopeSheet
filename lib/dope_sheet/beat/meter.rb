# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat
    class Meter < Data.define(:beats)
      def self.of(bar) = case bar
        when NilClass then Unmetered.new
        when Integer then whole(bar)
        else refuse(bar)
      end

      private_class_method def self.whole(bar) = bar.positive? ? new(beats: bar) : refuse(bar)

      private_class_method def self.refuse(bar) = raise(ArgumentError, "bar: is a whole number of beats, 1 or more, not #{bar.inspect}")

      def count(bar, beat) = ((bar - 1) * beats) + past(beat)

      def position(count) = place(Position.rounded(count))

      private def past(beat) = within?(beat) ? beat.to_f - 1 : raise(ArgumentError, "there's no beat #{beat} in a bar of #{beats}")

      private def within?(beat) = Range.new(1, beats + 1, true).cover?(beat)

      private def place(count) = Position.after(count.div(beats), count % beats)
    end
    private_constant :Meter
  end
end
