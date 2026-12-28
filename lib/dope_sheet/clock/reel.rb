# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Reel
      def initialize(part, kind)
        Point.of(part, 0.0)
        @part = part
        @kind = kind
        @corners = Corners.of(part, Moment.around(nil..))
        @stretches = {}
      end

      def elapsed(from, to) = indexes(from, to).sum(0.0) { gone(it, from, to) }

      def index(time) = @corners.index(time)

      def window(index) = @corners.window(index)

      def over(range) = @corners.over(range)

      def back_from(index) = @corners.back_from(index)

      def on_from(index) = @corners.on_from(index)

      def stretches(index) = @stretches[index] ||= draw(View.new(part: @part, window: window(index)))

      def arc(time) = stretches(index(time)).then { |arcs| arcs.bsearch { it.lasts?(time) } || arcs.fetch(-1) }

      private def draw(view) = Drawing.all(@kind.across(view.ends, view)).reject(&:jump?)

      private def indexes(*times) = Moment.span(times.map { index(it) }.sort)

      private def gone(index, from, to) = stretches(index).sum { it.gone(from, to) }
    end
    private_constant :Reel
  end
end
