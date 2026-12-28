# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat
    class Counting < Data.define(:beat, :time)
      def count = whole(between.round) || between

      private def between = since_origin / beat.length

      private def since_origin = time - beat.origin

      private def whole(count) = (count.to_f if now?(beat.at(count)))

      private def now?(moment) = (moment - time).abs <= Moment::GRAIN
    end
    private_constant :Counting
  end
end
