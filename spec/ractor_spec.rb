# frozen_string_literal: true

require "spec_helper"

# A non-main Ractor may only read shareable constants: these examples fail with
# Ractor::IsolationError as soon as the parser tables stop being deeply frozen.
# JRuby and TruffleRuby have no Ractor at all; Ractor#value, which the examples
# running code inside a Ractor rely on, came with Ruby 4.0.
ractor_value = defined?(Ractor) && Ractor.method_defined?(:value)

RSpec.describe "Ractor compatibility", if: defined?(Ractor) do # rubocop:disable RSpec/DescribeClass
  around do |example|
    experimental = Warning[:experimental]
    Warning[:experimental] = false
    example.run
  ensure
    Warning[:experimental] = experimental
  end

  it "exposes a shareable version string" do
    expect(Ractor.shareable?(HtmlBeautifier::VERSION::STRING)).to be(true)
  end

  it "beautifies inside a non-main Ractor", if: ractor_value do
    lines = Ractor.new { HtmlBeautifier.beautify("<div><p>hi</p></div>").lines.map(&:chomp) }.value

    expect(lines).to eq(["<div>", "  <p>hi</p>", "</div>"])
  end
end
