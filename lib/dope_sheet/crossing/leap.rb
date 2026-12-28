# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Leap < Data.define(:interval)
      include Gait

      def crosses?(mark) = super && finish.at?(mark)

      def reach(_film) = Reach.of([finish.number])

      def time_of(_mark) = finish.time
    end
    private_constant :Leap
  end
end
