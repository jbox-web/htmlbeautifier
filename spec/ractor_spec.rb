# frozen_string_literal: true

require "spec_helper"

# A non-main Ractor may only read shareable constants: these examples fail with
# Ractor::IsolationError as soon as the parser tables stop being deeply frozen.
RSpec.describe "Ractor compatibility" do # rubocop:disable RSpec/DescribeClass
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

  it "beautifies inside a non-main Ractor", if: RUBY_VERSION >= "4.0" do
    lines = Ractor.new { HtmlBeautifier.beautify("<div><p>hi</p></div>").lines.map(&:chomp) }.value

    expect(lines).to eq(["<div>", "  <p>hi</p>", "</div>"])
  end
end
