# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Point < Data.define(:time, :number)
      def self.of(part, time) = part.at(time).then { |number| number?(number) && new(time:, number:) }

      private_class_method def self.number?(answer) = answer.is_a?(Numeric) || raise(TypeError, "a clock is told by a part that answers a number, and this one answers #{answer.inspect}")

      def rise(other) = (other.number - number).abs
    end
  end
end
