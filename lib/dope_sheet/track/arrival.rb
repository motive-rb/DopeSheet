# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Arrival < Trip
      def join(channel) = [self, *channel.trip(finish).onward(finish)].reduce(channel) { |longer, trip| longer.go(trip) }

      def onward(time) = (time < finish) ? [with(timing: timing.with(start: time))] : []
    end
  end
end
