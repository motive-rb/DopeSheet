# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Reach < Data.define(:start, :finish, :way, :slack)
      def self.of(path, slack) = new(start: path.start.number, finish: path.finish.number, way: path.way, slack:)

      def takes?(moment) = left?(moment) && past(finish, moment) <= slack

      private def left?(moment) = past(start, moment) > Moment::GRAIN

      private def past(number, moment) = way * (moment - number)
    end
    private_constant :Reach
  end
end
