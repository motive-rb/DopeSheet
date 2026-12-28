# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Course
      def initialize(told)
        @told = told
        @reel = told.reel
        @frames = {}
      end

      def passes(range) = during(Moment.around(range))

      private def during(film) = footage(@reel.over(film)).passes.select { it.during?(film) }

      # What a pass does with a cue that's within a microsecond of where it starts
      # or ends depends on what the clock did before and does after.
      private def footage(indexes) = Footage.join([lead(indexes.begin), *frames(indexes), tail(indexes.end)])

      private def lead(index) = Footage.lead(frames(@reel.back_from(index)))

      private def tail(index) = Footage.tail(frames(@reel.on_from(index)))

      private def frames(indexes) = indexes.lazy.map { frame(it) }

      private def frame(index) = @frames[index] ||= Footage.new(runs: @reel.stretches(index).flat_map { runs(it) })

      private def runs(stretch) = Reading.from(@told.anchor(stretch.window), stretch).runs
    end
    private_constant :Course
  end
end
