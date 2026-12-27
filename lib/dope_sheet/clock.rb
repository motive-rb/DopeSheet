# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock < Data.define(:speed, :time)
    def initialize(speed: nil, time: nil)
      told = [(Speed.new(speed) if speed), (Hand.new(time) if time)].compact
      raise ArgumentError, "tell a clock either its speed: or its time:" unless told.one?

      @told = told.fetch(0)
      @course = Course.new(@told)
      super
    end

    def at(time) = @told.at(time)

    def elapsed(from, to) = @told.reel.elapsed(from, to)

    def passes(range) = @course.passes(range)

    def play(scene) = Sheet::Rerun.new(scene:, clock: self)

    def beat(_beat) = nil

    def marshal_dump
      # What a clock remembers would keep Marshal from loading it.
      to_h
    end

    def marshal_load(told) = initialize(**told)
  end
end
