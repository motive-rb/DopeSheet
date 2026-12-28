# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "lib/gate/manifest"
require_relative "lib/gate/public_names"
require_relative "lib/gate/surface"

desc "Fail when Steep finds a type error in a package (Steepfile has a target for each)"
task :steep do
  sh "bundle", "exec", "steep", "check"
end

desc "Fail when a signature of the gem is on the wrong side of sig/_internal/ for its constant, or those outside it don't validate alone"
task :surface do
  require File.expand_path("lib/dope_sheet")
  faults = Gate::Surface.new(root: ".", names: Gate::PublicNames.of(DopeSheet)).faults
  abort faults.join("\n") unless faults.empty?

  # RBS loads no signature under sig/_internal/ for the gem's users, so the rest have to stand alone.
  sh "bundle", "exec", "rbs", *Gate::Surface.signatures(".").flat_map { ["-I", it] }, "validate"
end

namespace :rbs do
  desc "Validate each package's signatures, with the libraries its manifest lists"
  task :validate do
    PACKAGES.each do |package|
      sh "bundle", "exec", "rbs", *Gate::Manifest.in(package.sig).libraries.flat_map { ["-r", it] }, "-I", package.sig, "validate"
    end
  end
end

namespace :docs do
  PACKAGES.each do |package|
    # RDoc reads the current folder when it is given no folder, so the task
    # skips RDoc for a package with nothing to document.
    desc "Fail when a public class, module, constant, or method of #{package.name} has no doc comment"
    task package.name do
      folders = package.documented
      next puts "#{package.name} has no lib/ or sig/ to document" if folders.empty?

      # The doc comments live in sig/, beside the signatures, so RDoc reads
      # both, and counts what sig/ documents. With --dry-run, RDoc only
      # reports, and writes nothing.
      sh "bundle", "exec", "rdoc", "--dry-run", "--quiet", "--coverage-report", *folders
    end
  end
end
