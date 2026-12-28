# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Crossing < Data.define(:run, :number, :way)
      def reached? = finish.at?(number) || past?(finish.number)

      def time = touched || search || finish.time

      private def finish = run.last

      private def touched = run.end_at(number)&.time

      private def search = run.span.bsearch { past?(run.at(it)) }

      private def past?(here) = [0, way].include?(here <=> number)
    end
    private_constant :Crossing
  end
end
