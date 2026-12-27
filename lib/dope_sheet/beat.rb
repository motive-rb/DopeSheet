# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat < Data.define(:length, :origin)
    def initialize(length:, origin: 0.0) = super

    def at(count) = origin + (count * length)

    def later(seconds) = with(origin: origin + seconds)

    def nearest(time) = at(((time - origin) / length).round)

    def within(range) = after(range.begin).take_while { Moment.in?(it, range) }.to_a

    private def after(time) = beats(count(time)).drop_while { Moment.to_come?(time, it) }

    private def beats(first) = Enumerator.produce(first) { it + 1 }.lazy.map { at(it) }

    private def count(time) = ((time - origin) / length).floor
  end
end
