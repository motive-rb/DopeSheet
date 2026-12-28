# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  module Floating
    def self.of(number) = number.is_a?(Integer) ? number.to_f : number
  end
  private_constant :Floating
end
