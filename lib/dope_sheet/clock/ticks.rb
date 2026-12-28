# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Clock
    class Ticks < Data.define(:length)
      include Windowed

      def index(time)
        raise ArgumentError, "the part may never stop, so ask about a range with two ends" if time + length == time

        (time / length).floor
      end

      def window(index) = Window.new(from: index * length, to: (index + 1) * length)

      def back_from(number)
        # Nobody can say how long a part has stood where it is, so a clock that has
        # stood there since 0 counts as one that always has.
        (number - 1).downto([number, index(0.0)].min - 1)
      end

      def on_from(number) = [index(window(number).to)]
    end
    private_constant :Ticks
  end
end
