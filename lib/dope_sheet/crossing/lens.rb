# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Lens < Data.define(:part)
      INSTANT = 1.1 * Moment::GRAIN

      # How many looks a sweep takes.
      ENOUGH = 5
      private_constant :ENOUGH

      def look(time) = Look.at(part, time)

      def corner(time) = look(time).resting

      def edge(time) = case part
        when Cornered then corner(time)
        else look(time)
      end

      def before(look) = look(look.time - INSTANT)

      def after(look) = look(look.time + INSTANT)

      def fill(looks) = (looks.size < ENOUGH) ? fill(finer(looks)) : looks

      private def finer(looks) = looks.each_cons(2).flat_map { started(it) } + looks.last(1)

      private def started(looks) = [looks.fetch(0), midway(looks)]

      private def midway(looks) = look(Interval.across(looks).time(0.5))
    end
    private_constant :Lens
  end
end
