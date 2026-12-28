# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Sheet
    class Start < Floating.define(:time)
      def self.put(part, time) = time.zero? ? part : Clocked.of(part, new(time:))

      def at(film) = film - time

      def before(range) = Moment.around(range).then { Range.new(at(it.begin), at(it.end)) }

      def delay(cue) = cue&.later(time)

      def play(scene) = Delayed.new(scene:, start: self)

      def beat(beat) = beat&.later(time)
    end
    private_constant :Start
  end
end
