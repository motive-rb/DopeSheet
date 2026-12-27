# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Arrival < Trip
      def join(plan) = [self, *plan.latest(finish).onward(finish)].reduce(plan) { |longer, trip| longer.add(trip) }

      def onward(time) = (time < finish) ? [with(timing: timing.with(start: time))] : []
    end
  end
end
