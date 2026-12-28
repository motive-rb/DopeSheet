# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Lap < Data.define(:search, :window)
      def gaits = last_step.jump? ? cut_short : along(finish)

      private def cut_short = along(last_step.start) << last_step.gait

      # However smooth the whole seems, look along each quarter of it.
      private def along(finish) = search.gaits(quarters(finish))

      private def quarters(finish) = lens.fill([start, finish]).each_cons(2)

      private def start = lens.edge(window.from)

      private def finish = lens.edge(window.to)

      # Just before a corner, the part is already past it.
      private def last_step = Step.up_to(lens, finish)

      private def lens = search.lens
    end
    private_constant :Lap
  end
end
