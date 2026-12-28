# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat < Data.define(:length, :origin)
    def initialize(length:, origin: 0.0) = super

    def at(count) = origin + (count * length)

    def count(time) = nearly(time).then { |count| whole(count.round, time) || count }

    def later(seconds) = with(origin: origin + seconds)

    def nearest(time) = at(count(time).round)

    def within(range) = counts(range).map { at(it) }.select { Moment.in?(it, range) }

    private def counts(range) = Range.new(last_by(range.begin), last_by(range.end))

    private def last_by(time) = count(time).floor

    private def nearly(time) = (time - origin) / length

    private def whole(count, time) = (count.to_f if (at(count) - time).abs <= Moment::GRAIN)
  end
end
