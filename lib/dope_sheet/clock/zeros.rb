# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Zeros < Data.define(:series)
      def to_a = crossed.filter_map { search(it) }

      private def crossed = series.steady? ? [] : spans.select { crossed?(it) }

      # Between two places where a curve turns, it crosses zero once at most.
      private def spans = [-1.0, *turns, 1.0].each_cons(2).map { Moment.span(it) }

      private def turns = Zeros.new(series: series.slope).to_a

      private def crossed?(span) = above?(span.begin) != above?(span.end)

      private def search(span) = above?(span.end).then { |side| span.bsearch { above?(it) == side } }

      private def above?(place) = !series.at(place).negative?
    end
  end
end
