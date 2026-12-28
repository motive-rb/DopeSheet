# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Crossing
    class Multiples < Data.define(:step)
      def initialize(step:) = step.zero? ? raise(ArgumentError, "every: can't be 0, which has no multiples but itself") : super

      def between(reach) = counts(reach).map { it * step }

      def near?(reach) = counts(reach).any?

      private def counts(reach) = reach.blurred.counts(step)
    end
    private_constant :Multiples
  end
end
