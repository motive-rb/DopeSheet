# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Hold < Arrival
      def self.from(time, value) = new(timing: Timing.at(time), move: Cut.new(to: value))

      def at(time) = over?(time) ? move.to : origin.at(time)

      private def origin_after(leg) = Rest.new(leg.at(start))
    end
    private_constant :Hold
  end
end
