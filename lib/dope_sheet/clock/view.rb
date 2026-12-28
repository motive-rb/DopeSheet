# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class View < Data.define(:part, :window)
      # A part of DopeSheet's is past a corner from a microsecond before it, so what
      # comes before the corner is there to see no later than a hair before that.
      EARLY = 1.1 * Moment::GRAIN
      private_constant :EARLY

      def at(time) = (time > latest) ? further(time) : part.at(time)

      def ends = [window.from, window.to].map { Point.of(self, it) }

      def legs(looks) = looks.map { seen(it.time) }.each_cons(2).map { Moment.span(it) }

      private def seen(time) = [time, latest].min

      private def latest = window.to - EARLY

      # The part goes as far in the next moment as it did in the last.
      private def further(time) = (2 * limit) - mirrored(time)

      private def limit = part.at(latest)

      private def mirrored(time) = part.at((2 * latest) - time)
    end
    private_constant :View
  end
end
