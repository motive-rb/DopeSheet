# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock < Floating.define(:speed, :time)
    include Remembering

    def initialize(speed: nil, time: nil)
      told = [(Speed.new(speed) if speed), (Hand.new(time) if time)].compact
      raise ArgumentError, "tell a clock either its speed: or its time:" unless told.one?

      @told = told.fetch(0)
      @course = Course.new(@told)
      super
    end

    def at(time) = Floating.of(@told.at(Floating.of(time)))

    def elapsed(from, to) = @told.reel.elapsed(Floating.of(from), Floating.of(to))

    def passes(range) = @course.passes(range)

    def play(scene) = Rerun.new(scene:, clock: self)

    def beat(_beat) = nil
  end
end
