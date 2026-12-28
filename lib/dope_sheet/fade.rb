# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Fade < Floating.define(:start, :finish, :fade_in, :fade_out)
    include Cornered

    class In < Data.define(:start, :length)
      def at(time) = Moment.come?(start + length, time) ? 1.0 : share(time)

      private def share(time) = [0.0, (time - start).fdiv(length)].max
    end

    class Out < Data.define(:finish, :length)
      def at(time) = Moment.come?(finish, time) ? 0.0 : share(time)

      private def share(time) = [1.0, (finish - time).fdiv(length)].min
    end
    private_constant :In, :Out

    def initialize(start:, finish: Float::INFINITY, fade_in: 0.0, fade_out: 0.0) = super

    def at(time) = [rise.at(time), fall.at(time)].min

    def corners(_film = nil) = [start, start + fade_in, finish - fade_out, finish]

    private def rise = In.new(start, fade_in)

    private def fall = Out.new(finish, fade_out)
  end
end
