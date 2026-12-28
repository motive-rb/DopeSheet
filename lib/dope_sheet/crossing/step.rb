# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Step < Data.define(:lens, :interval)
      # How many times as far as in the moments around it a number has to go in one
      # step for the step to be a jump. A curve that starts or stops at an endless speed
      # goes less than 3 times as far.
      SUDDEN = 10
      private_constant :SUDDEN

      def self.up_to(lens, finish) = new(lens:, interval: Interval.new(from: lens.before(finish), to: finish))

      def start = interval.from

      def gait = jump? ? Leap.new(interval:) : Walk.new(lens:, interval:)

      def jump? = interval.rise > slack

      private def slack = Crossing.leeway(finish.number) + (SUDDEN * around)

      private def around = [before, after].map(&:rise).max

      private def before = Interval.new(from: lens.before(start), to: start)

      private def after = Interval.new(from: finish, to: lens.after(finish))

      private def finish = interval.to
    end
    private_constant :Step
  end
end
