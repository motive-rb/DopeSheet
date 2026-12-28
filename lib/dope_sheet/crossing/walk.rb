# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Walk < Data.define(:lens, :interval)
      include Gait

      def time_of(mark) = (time_past(mark) unless finish.at?(mark)) || finish.time

      private def time_past(mark) = interval.span.bsearch { past?(it, mark) }

      private def past?(time, mark) = lens.look(time).past?(mark, way)
    end
  end
end
