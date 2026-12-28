# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Entry < Data.define(:change, :leg)
      def self.opening(trip) = new(change: trip, leg: Leg.new(passage: Passage.opening(trip)))

      def start = change.start

      def to_come?(time) = Moment.to_come?(start, time)

      def follows?(other) = change.follows?(other)

      def corners(till) = [start, *leg.corners.select { it.between?(start, till) }, till]

      def followed_by(change) = Entry.new(change:, leg: change.after(leg))
    end
    private_constant :Entry
  end
end
