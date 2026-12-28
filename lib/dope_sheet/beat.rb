# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat < Data.define(:length, :origin, :bar)
    def initialize(length:, origin: 0.0, bar: nil)
      Meter.of(bar)
      length, origin = [length, origin].map { Floating.of(it) }
      super
    end

    def at(count) = origin + (count * length)

    def count(time) = Counting.new(beat: self, time:).count

    def time(bar:, beat: 1.0) = at(meter.count(bar, beat))

    def position(time) = meter.position(count(time))

    def later(seconds) = with(origin: origin + seconds)

    def nearest(time) = at(count(time).round)

    def within(range) = counts(range).map { at(it) }.select { Moment.in?(it, range) }

    private def meter = Meter.of(bar)

    private def counts(range) = Range.new(last_by(range.begin), last_by(range.end))

    private def last_by(time) = count(time).floor
  end
end
