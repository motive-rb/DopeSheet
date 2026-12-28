# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "fileutils"
require "tmpdir"
require "gate/public_names"
require "gate/surface"

class SurfaceTest < Minitest::Test
  module Billing
    TAXES = { sales: 1 }.freeze

    class Invoice
      class Line; end
      class Rounding; end
      private_constant :Rounding
    end

    Total = Invoice::Line
  end

  PUBLIC = <<~RBS
    module SurfaceTest::Billing
      TAXES: Hash[Symbol, Integer]
      class Total = Invoice::Line

      type cents = Integer

      class Invoice
        class Line
        end
      end
    end
  RBS

  ROUNDING = <<~RBS
    class SurfaceTest::Billing::Invoice
      class Rounding
      end
    end
  RBS

  def test_the_public_names_are_every_constant_that_code_outside_can_name
    names = %w[Billing Billing::Invoice Billing::Invoice::Line Billing::TAXES Billing::Total].map { "SurfaceTest::#{it}" }

    assert_equal names, Gate::PublicNames.of(Billing).sort
  end

  def test_each_signature_on_its_side_is_no_fault = assert_empty faults("sig/billing.rbs" => PUBLIC, "sig/_internal/rounding.rbs" => ROUNDING)

  def test_a_private_signature_outside_internal_is_a_fault
    fault = "sig/rounding.rbs: SurfaceTest::Billing::Invoice::Rounding is private, so its signature belongs under sig/_internal/"

    assert_equal [fault], faults("sig/billing.rbs" => PUBLIC, "sig/rounding.rbs" => ROUNDING)
  end

  def test_a_public_name_that_only_internal_declares_is_a_fault
    found = faults("sig/_internal/billing.rbs" => PUBLIC)

    assert_includes found, "SurfaceTest::Billing::Invoice is public, so its signature belongs in sig/, outside sig/_internal/"
    assert_equal 5, found.size
  end

  private def faults(files) = Dir.mktmpdir("gate-surface-") do |root|
    files.each do |path, text|
      FileUtils.mkdir_p(File.dirname(File.join(root, path)))
      File.write(File.join(root, path), text)
    end
    Gate::Surface.new(root:, names: Gate::PublicNames.of(Billing)).faults
  end
end
