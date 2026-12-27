# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Timing < Data.define(:start, :finish)
      def self.at(time) = new(start: time, finish: time)

      def under_way?(time) = time < finish && start.finite?

      def progress(time) = under_way?(time) ? share(time) : 1.0

      private def share(time) = (time - start).fdiv(finish - start)
    end
  end
end
