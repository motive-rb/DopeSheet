# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Leg < Data.define(:passage, :nudges)
      def self.opening(trip) = new(passage: Passage.opening(trip))

      def initialize(passage:, nudges: Nudges::NONE) = super

      def finish = passage.finish

      def corners = [*passage.corners, *nudges.corners]

      def nudged(nudge) = with(nudges: nudges.add(nudge))

      def at(time) = nudges.at(time, passage.at(time))

      def landed(time) = [passage.landed(time), *nudges.landed(time)].max

      def going(time) = passage.going(time) + nudges.going(time)

      def origin_at(time) = passage.starting?(time) ? passage.origin : given_over(time, going(time))

      private def given_over(time, going) = Leg.new(passage: Handover.of(without(going), time).passage, nudges: going)

      private def without(going) = with(nudges: nudges + going.scaled(-1.0))
    end
    private_constant :Leg
  end
end
