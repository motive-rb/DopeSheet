# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Mark < Data.define(:number)
      def self.told(of: nil, every: nil)
        raise ArgumentError, "say which marks to look for, with either of: or every:" unless [of, every].one?

        every ? Multiples.new(step: every.abs.to_f) : new(number: of.to_f)
      end

      def between(reach) = near?(reach) ? [number] : []

      def near?(reach) = reach.blurred.covers?(number)
    end
    private_constant :Mark
  end
end
