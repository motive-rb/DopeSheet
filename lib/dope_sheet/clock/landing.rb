# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Landing < Data.define(:time, :number, :way)
      def self.at(point, way) = new(time: point.time, number: point.number, way:)

      def during?(range) = range.cover?(time)

      def cues(list, _range) = list.cues_in(number..number).map { it.replayed(time, way) }
    end
    private_constant :Landing
  end
end
