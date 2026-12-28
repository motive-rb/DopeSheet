# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Dial < Data.define(:channel, :ease)
    include Cornered

    def self.steady(setting, ease: :linear) = new(channel: Channel.steady(Floating.of(setting)), ease:)

    def turn(to, at:, over:) = with(channel: channel.move(Track::Move.along(ease, to), Timing.over(at, over)))

    def at(time) = channel.at(Floating.of(time))

    def setting = at(-Float::INFINITY)

    def corners(film = Moment.around(nil..)) = channel.corners(film)
  end
end
