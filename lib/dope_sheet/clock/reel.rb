# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Reel
      def initialize(part, teller)
        Point.of(part, 0.0)
        @part = part
        @teller = teller
        @corners = Corners.of(part)
        @stretches = {}
      end

      def elapsed(from, to) = indexes(from, to).sum(0.0) { gone(it, from, to) }

      def index(time) = @corners.index(time)

      def window(index) = @corners.window(index)

      def over(range) = Range.new(index(range.begin), index(range.end))

      def back_from(index) = @corners.back_from(index)

      def on_from(index) = @corners.on_from(index)

      def stretches(index) = @stretches[index] ||= Sketch.of(@part, window(index)).looks.map { @teller.stretch(it) }

      private def indexes(*times) = Moment.span(times.map { index(it) }.sort)

      private def gone(index, from, to) = stretches(index).sum { it.gone(from, to) }
    end
  end
end
