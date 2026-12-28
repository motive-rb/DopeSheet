# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  module Remembering
    def marshal_dump
      # What a value remembers would keep Marshal from loading it.
      to_h
    end

    def marshal_load(members) = initialize(**members)
  end
  private_constant :Remembering
end
