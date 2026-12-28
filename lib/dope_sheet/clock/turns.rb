# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Turns < Data.define(:arc)
      def to_a = arc.legs.filter_map { change(it, way_at(it.end)) }

      private def change(leg, way) = (leg.bsearch { way_at(it) == way } unless way_at(leg.begin) == way)

      private def way_at(time) = arc.way_at(time)
    end
    private_constant :Turns
  end
end
