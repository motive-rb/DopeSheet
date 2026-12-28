# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Tween < Data.define(:from, :to, :duration, :ease, :start)
    include Cornered

    def initialize(from:, to:, duration:, ease: :linear, start: 0.0)
      from, to, duration, start = [from, to, duration, start].map { Floating.of(it) }
      super
    end

    def at(time) = from + travel(progress(time))

    def progress(time) = duration.positive? ? eased(time) : 1.0

    def done?(time) = Moment.come?(start + duration, time)

    def corners(_film = nil) = [0.0, 0.5, 1.0].map { start + (duration * it) }

    private def travel(share) = (to - from) * share

    private def eased(time) = Ease.call(ease, gone(time))

    private def gone(time) = done?(time) ? 1.0 : (time - start) / duration
  end
end
