# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Pause < Timing
      def self.unless(moves, start:, finish:) = (moves.empty? ? self : Timing).new(start:, finish:)

      def precedes?(other) = Moment.come?(finish, other.finish)

      def leads_to?(time) = over?(time)
    end
    private_constant :Pause
  end
end
