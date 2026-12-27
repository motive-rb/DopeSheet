# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Window < Data.define(:from, :to, :early)
      def initialize(from:, to:, early: 0.0) = super

      def lens = Lens.new(first: from, last: latest)

      def narrow? = lens.narrow?

      def nearest(time) = time.clamp(from, to)

      def shared(from, to) = nearest(to) - nearest(from)

      def before(time) = with(to: time, early: 0.0)

      def after(time) = with(from: time)

      def outside(first, last) = [before(first), after(last)].reject(&:narrow?)

      def halves = [before(halfway), after(halfway)]

      private def latest = to - margin

      private def margin = [early, half].min

      private def halfway = from + half

      private def half = (to - from) / 2
    end
  end
end
